require('dotenv').config();
const express = require('express');
const { createClient } = require('@supabase/supabase-js');
const path = require('path');

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));
// 获取真实IP（部署在 Render 等反向代理后必须）
app.set('trust proxy', true);

// ============ Supabase 配置（从环境变量读取） ============
const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_ANON_KEY = process.env.SUPABASE_ANON_KEY;
const SUPABASE_SERVICE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;
const ADMIN_EMAIL = process.env.ADMIN_EMAIL || '1757349561@qq.com';

if (!SUPABASE_URL || !SUPABASE_SERVICE_KEY) {
  console.error('❌ 缺少环境变量 SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY');
  process.exit(1);
}

// 客户端连接（用于普通登录校验）
const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
// 管理端连接（service_role，用于创建/禁用/删除/重置用户、写日志）
const supabaseAdmin = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

// ============ 工具函数 ============

// 取客户端真实 IP（兼容 Render / Cloudflare / Nginx 等反向代理）
function clientIp(req) {
  const clean = (v) => String(v || '').split(',')[0].trim().replace(/^::ffff:/, '');
  // Cloudflare 注入的真实客户端 IP（优先级最高，客户端无法伪造）
  const cf = clean(req.headers['cf-connecting-ip']);
  if (cf) return cf;
  // Vercel 注入的原始客户端 IP
  const vercel = clean(req.headers['x-vercel-forwarded-for']);
  if (vercel) return vercel;
  // Nginx / 反向代理常用
  const real = clean(req.headers['x-real-ip']);
  if (real) return real;
  // X-Forwarded-For 第一个为原始客户端
  const fwd = clean(req.headers['x-forwarded-for']);
  if (fwd) return fwd;
  return clean(req.ip) || req.connection?.remoteAddress || '未知IP';
}

function isPrivateIp(ip) {
  if (!ip) return true;
  const c = String(ip).replace(/^::ffff:/, '');
  return c === '::1' || c === '127.0.0.1' || c.startsWith('127.') || c.startsWith('10.') ||
    c.startsWith('192.168.') || c.startsWith('172.');
}

// IP 归属地缓存（成功 24h，失败 5min），避免免费接口限流
const geoCache = new Map();
const GEO_TTL_OK = 24 * 60 * 60 * 1000;
const GEO_TTL_FAIL = 5 * 60 * 1000;

async function fetchJson(url, timeoutMs = 4000) {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeoutMs);
  try {
    const res = await fetch(url, {
      signal: ctrl.signal,
      headers: { 'User-Agent': 'changxiangsi' }
    });
    if (!res.ok) throw new Error('bad status ' + res.status);
    return await res.json();
  } finally {
    clearTimeout(timer);
  }
}

// IP → 国家/地区（多源兜底：ipwho.is → ip-api.com → ipapi.co）
async function getIpGeo(ip) {
  if (isPrivateIp(ip)) return '内网地址';

  const now = Date.now();
  const cached = geoCache.get(ip);
  if (cached && now - cached.t < cached.ttl) return cached.v;

  let area = '';
  const setCache = (v, ok) => geoCache.set(ip, { v, t: now, ttl: ok ? GEO_TTL_OK : GEO_TTL_FAIL });

  // 1) ipwho.is（HTTPS，免费、无需 key、额度宽松）
  try {
    const g = await fetchJson(`https://ipwho.is/${encodeURIComponent(ip)}`);
    if (g && g.success !== false) {
      area = [g.country, g.region, g.city].filter(Boolean).join(' ').trim();
    }
  } catch (e) { /* 尝试下一个源 */ }

  // 2) ip-api.com（HTTP 免费版，英文返回以兼容 iOS 地区映射）
  if (!area) {
    try {
      const g = await fetchJson(
        `http://ip-api.com/json/${encodeURIComponent(ip)}?fields=status,country,regionName,city`);
      if (g && g.status === 'success') {
        area = [g.country, g.regionName, g.city].filter(Boolean).join(' ').trim();
      }
    } catch (e) { /* 尝试下一个源 */ }
  }

  // 3) ipapi.co（原接口，限流时会失败）
  if (!area) {
    try {
      const g = await fetchJson(`https://ipapi.co/${encodeURIComponent(ip)}/json/`);
      area = [g.country_name, g.region, g.city].filter(Boolean).join(' ').trim();
    } catch (e) { /* 全部失败 */ }
  }

  if (!area) {
    setCache('地区解析失败', false);
    return '地区解析失败';
  }
  setCache(area, true);
  return area;
}

// 鉴权中间件
async function authMiddleware(req, res, next) {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ error: '未登录' });
  const { data: { user }, error } = await supabase.auth.getUser(token);
  if (error || !user) return res.status(401).json({ error: '登录失效' });
  req.user = user;
  next();
}

// 判断是否管理员
function isAdmin(user) {
  return user.email === ADMIN_EMAIL || user.user_metadata?.isAdmin === true;
}

// 写登录日志
async function writeLog(email, pwd, ip, area, status) {
  try {
    await supabaseAdmin.from('login_logs').insert([{
      email, input_pwd: pwd, ip, area, status
    }]);
  } catch (e) { /* 日志失败不影响登录 */ }
}

// ============ 认证接口 ============

// 登录（成功/失败都记录日志；禁用账号拦截）
app.post('/api/login', async (req, res) => {
  const { email, password } = req.body || {};
  const ip = clientIp(req);
  // App 端可直连解析并上报归属地（服务端限流/不可达时兜底）；网页端不传则服务端解析
  const clientArea = typeof req.body?.area === 'string'
    ? req.body.area.replace(/[\r\n]+/g, ' ').trim().slice(0, 200)
    : '';
  const area = clientArea || await getIpGeo(ip);
  const { data, error } = await supabase.auth.signInWithPassword({ email, password });

  if (error) {
    await writeLog(email || '', password || '', ip, area, 'fail');
    return res.status(401).json({ error: '账号或密码错误' });
  }
  // 登录成功
  const meta = data.user.user_metadata || {};
  if (meta.status === 'disabled') {
    await writeLog(email, password, ip, area, 'fail');
    return res.status(403).json({ error: '该账号已被管理员禁止登录' });
  }
  await writeLog(email, password, ip, area, 'success');
  res.json({
    token: data.session.access_token,
    refresh_token: data.session.refresh_token,
    user: { email: data.user.email, name: meta.name || '', isAdmin: isAdmin(data.user), status: meta.status || 'active' }
  });
});

// 刷新登录令牌（"记住我"长期自动登录用）
app.post('/api/refresh', async (req, res) => {
  const { refresh_token } = req.body || {};
  if (!refresh_token) return res.status(400).json({ error: '缺少 refresh_token' });
  const { data, error } = await supabase.auth.refreshSession({ refresh_token });
  if (error || !data?.session) return res.status(401).json({ error: '登录已过期，请重新登录' });
  res.json({
    token: data.session.access_token,
    refresh_token: data.session.refresh_token,
    user: { email: data.user.email, name: (data.user.user_metadata || {}).name || '', isAdmin: isAdmin(data.user), status: (data.user.user_metadata || {}).status || 'active' }
  });
});

// 当前登录用户信息
app.get('/api/user', authMiddleware, (req, res) => {
  const meta = req.user.user_metadata || {};
  res.json({ email: req.user.email, name: meta.name || '', isAdmin: isAdmin(req.user), status: meta.status || 'active' });
});

// ============ 任务接口 ============

app.get('/api/tasks', authMiddleware, async (req, res) => {
  const { data, error } = await supabaseAdmin.from('tasks').select('*').order('id');
  if (error) return res.status(500).json({ error: error.message });
  let rows = data || [];
  // 普通用户按"可见任务"过滤；管理员与未设置的用户看到全部
  if (!isAdmin(req.user)) {
    const meta = req.user.user_metadata || {};
    const vt = meta.visible_tasks;
    if (Array.isArray(vt) && vt.length) {
      const set = new Set(vt.map(String));
      rows = rows.filter(t => set.has(String(t.id)));
    }
  }
  res.json(rows);
});

// 批量保存任务（新增/更新，并删除不在列表中的任务）
app.post('/api/tasks', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const list = req.body || [];
  const keepIds = [];
  for (const item of list) {
    if (item.id) {
      keepIds.push(item.id);
      await supabaseAdmin.from('tasks').update({ name: item.name, target_beijing_time: item.targetBeijingTime }).eq('id', item.id);
    } else {
      const { data } = await supabaseAdmin.from('tasks').insert({ name: item.name, target_beijing_time: item.targetBeijingTime }).select();
      if (data && data[0]) keepIds.push(data[0].id);
    }
  }
  // 删除列表中已不存在的任务（兜底）
  const { data: all } = await supabaseAdmin.from('tasks').select('id');
  const delIds = (all || []).filter(t => !keepIds.includes(t.id)).map(t => t.id);
  if (delIds.length) await supabaseAdmin.from('tasks').delete().in('id', delIds);
  res.json({ ok: true });
});

// 删除单个任务
app.delete('/api/task/:id', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  await supabaseAdmin.from('tasks').delete().eq('id', req.params.id);
  res.json({ ok: true });
});

// 保存单个任务（仅新增/更新该任务，不影响其他任务）
app.post('/api/task', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { id, name, targetBeijingTime } = req.body || {};
  if (!name || !targetBeijingTime) return res.status(400).json({ error: '任务名称和时间不能为空' });
  if (id) {
    const { error } = await supabaseAdmin.from('tasks').update({ name, target_beijing_time: targetBeijingTime }).eq('id', id);
    if (error) return res.status(500).json({ error: error.message });
  } else {
    const { error } = await supabaseAdmin.from('tasks').insert({ name, target_beijing_time: targetBeijingTime });
    if (error) return res.status(500).json({ error: error.message });
  }
  res.json({ ok: true });
});

// ============ 用户管理接口（仅管理员） ============

app.get('/api/all-users', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { data, error } = await supabaseAdmin.auth.admin.listUsers();
  if (error) return res.status(500).json({ error: error.message });
  res.json(data.users);
});

app.post('/api/create-user', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { email, password } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: '邮箱和密码不能为空' });
  const { data, error } = await supabaseAdmin.auth.admin.createUser({
    email, password, email_confirm: true,
    user_metadata: { isAdmin: false, status: 'active' }
  });
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/set-user-tasks', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { userId, taskIds } = req.body || {};
  if (!userId || !Array.isArray(taskIds)) return res.status(400).json({ error: '参数不完整' });
  // 读取现有 user_metadata 再合并，避免覆盖 isAdmin / status
  const { data: cur, error: gErr } = await supabaseAdmin.auth.admin.getUserById(userId);
  if (gErr || !cur) return res.status(500).json({ error: '未找到该用户' });
  const meta = cur.user_metadata || {};
  const { error } = await supabaseAdmin.auth.admin.updateUserById(userId, {
    user_metadata: { ...meta, visible_tasks: taskIds.map(String) }
  });
  if (error) return res.status(500).json({ error: error.message });
  res.json({ ok: true });
});

// 管理员设置用户名称（昵称），合并 user_metadata 防覆盖
app.post('/api/set-user-name', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { userId, name } = req.body || {};
  if (!userId || !name || !String(name).trim()) return res.status(400).json({ error: '参数不完整' });
  const { data: cur, error: gErr } = await supabaseAdmin.auth.admin.getUserById(userId);
  if (gErr || !cur) return res.status(500).json({ error: '未找到该用户' });
  const meta = cur.user_metadata || {};
  const { error } = await supabaseAdmin.auth.admin.updateUserById(userId, {
    user_metadata: { ...meta, name: String(name).trim() }
  });
  if (error) return res.status(500).json({ error: error.message });
  res.json({ ok: true });
});

app.post('/api/set-user-status', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { userId, status } = req.body || {};
  if (userId === 'disabled') return res.status(400).json({ error: '无效参数' });
  const { data, error } = await supabaseAdmin.auth.admin.updateUserById(userId, {
    user_metadata: { status }
  });
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.post('/api/reset-pwd', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { userId, newPwd } = req.body || {};
  if (!userId || !newPwd) return res.status(400).json({ error: '参数不完整' });
  const { data, error } = await supabaseAdmin.auth.admin.updateUserById(userId, { password: newPwd });
  if (error) return res.status(500).json({ error: error.message });
  res.json({ ok: true });
});

app.delete('/api/user/:uid', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  await supabaseAdmin.auth.admin.deleteUser(req.params.uid);
  res.json({ ok: true });
});

// ============ 登录日志接口（仅管理员） ============

app.get('/api/login-logs', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { data, error } = await supabaseAdmin.from('login_logs').select('*').order('id', { ascending: false }).limit(500);
  if (error) return res.status(500).json({ error: error.message });
  res.json(data);
});

app.delete('/api/login-logs/:id', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const { error } = await supabaseAdmin.from('login_logs').delete().eq('id', req.params.id);
  if (error) return res.status(500).json({ error: error.message });
  res.json({ ok: true });
});

// 按邮箱一键删除该用户全部登录日志
app.delete('/api/login-logs', authMiddleware, async (req, res) => {
  if (!isAdmin(req.user)) return res.status(403).json({ error: '无权限' });
  const email = req.query.email;
  if (!email) return res.status(400).json({ error: '参数缺失' });
  const { error } = await supabaseAdmin.from('login_logs').delete().eq('email', email);
  if (error) return res.status(500).json({ error: error.message });
  res.json({ ok: true });
});

// 首页
app.get('/', (req, res) => res.sendFile(path.join(__dirname, 'public', 'login.html')));

// 404 兜底：非 API 路径一律回登录页
app.use('/api', (req, res) => res.status(404).json({ error: '接口不存在' }));

module.exports = app;

// 直接运行时才启动监听（Vercel 等无服务器平台由平台接管，只需导出 app）
if (require.main === module) {
  const PORT = process.env.PORT || 3000;
  app.listen(PORT, () => {
    console.log('==============================================');
    console.log('  长相思匹配时间发布系统 v4.0（完整建站版）');
    console.log(`  访问地址：http://localhost:${PORT}`);
    console.log(`  管理员账号：${ADMIN_EMAIL}`);
    console.log('==============================================');
  });
}
