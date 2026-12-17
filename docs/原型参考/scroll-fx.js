/* 校园避雷针 · 原型滚动动效层
 * 内容：顶部滚动进度条 / 进入视口的渐显上浮 / 首屏跑马灯速递 / 首屏视差水印 / 数字滚动
 * 不修改内容与数据，只加动效；prefers-reduced-motion 时全部关闭。
 */
(function () {
  'use strict';
  /* 屏页页眉页码进度条（始终显示，不依赖动效开关） */
  (function () {
    var screens = document.querySelectorAll('.screen');
    var tags = document.querySelectorAll('.screen-tag');
    if (!screens.length || !tags.length) return;
    function pad(n) { return (n < 10 ? '0' : '') + n; }
    for (var t = 0; t < tags.length; t++) {
      var tag = tags[t];
      if (tag.querySelector('.fx-page-meter')) continue;
      var screen = tag.closest ? tag.closest('.screen') : null;
      var idx = Array.prototype.indexOf.call(screens, screen) + 1;
      if (idx < 1) continue;
      var meter = document.createElement('span');
      meter.className = 'fx-page-meter';
      var segs = '';
      for (var k = 1; k <= screens.length; k++) { segs += '<i class="' + (k <= idx ? 'on' : '') + '"></i>'; }
      meter.innerHTML = '<span class="fx-page-label">' + pad(idx) + ' / ' + pad(screens.length) + '</span><span class="fx-page-track">' + segs + '</span>';
      var note = tag.lastElementChild;
      if (note) tag.insertBefore(meter, note); else tag.appendChild(meter);
    }
  })();

  /* 页眉进度线：与页眉页码条共用同一个滚动进度 */
  function fxProgress() {
    var h = document.documentElement;
    var max = h.scrollHeight - h.clientHeight;
    var ratio = max > 0 ? (h.scrollTop / max) : 0;
    h.style.setProperty('--fx-progress', (ratio * 100) + '%');
    h.style.setProperty('--fx-progress-ratio', ratio.toFixed(5));
  }
  var fxTicking = false;
  window.addEventListener('scroll', function () {
    if (!fxTicking) { fxTicking = true; requestAnimationFrame(function () { fxTicking = false; fxProgress(); }); }
  }, { passive: true });
  window.addEventListener('resize', fxProgress);
  fxProgress();

  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduce) return;

  var style = document.createElement('style');
  style.textContent = [
    /* 顶部滚动进度 */
    /* 渐显上浮 */
    '.fx-reveal{opacity:0;transform:translateY(16px);transition:opacity .5s cubic-bezier(.7,0,.2,1),transform .5s cubic-bezier(.7,0,.2,1)}',
    '.fx-reveal.in{opacity:1;transform:translateY(0)}',
    /* 首屏水印视差 */
    '.hero{will-change:transform}',
    '.hero::after{transition:transform .1s linear}',
    /* 跑马灯 */
    '.fx-ticker{position:relative;overflow:hidden;background:#191919;color:#EFEFE9;border:none;margin:8px 0 10px;height:40px;display:flex;align-items:center;font-family:"Cascadia Mono","Consolas",monospace;font-size:11px;letter-spacing:.6px}',
    '.fx-ticker .fx-track{display:flex;white-space:nowrap;will-change:transform;animation:fx-marquee 38s linear infinite}',
    '.fx-ticker:hover .fx-track{animation-play-state:paused}',
    '.fx-ticker .fx-item{padding:0 18px;display:inline-flex;align-items:center;gap:6px}',
    '.fx-ticker .fx-item b{color:#FFE81A;font-weight:600}',
    '.fx-ticker .fx-item i{font-style:normal;color:#FFE81A;margin-right:2px}',
    '@keyframes fx-marquee{from{transform:translateX(0)}to{transform:translateX(-50%)}}',
    /* 滚动提示 */
    '.fx-scroll-cue{position:absolute;left:50%;bottom:10px;transform:translateX(-50%);font-family:"Cascadia Mono","Consolas",monospace;font-size:10px;letter-spacing:2px;color:#8A8A8A;display:flex;align-items:center;gap:6px;pointer-events:none;transition:opacity .3s}',
    '.fx-scroll-cue::after{content:"";width:1px;height:18px;background:#FFE81A;animation:fx-cue 1.6s ease-in-out infinite}',
    '@keyframes fx-cue{0%,100%{transform:scaleY(.35);opacity:.4}50%{transform:scaleY(1);opacity:1}}'
  ].join('\n');
  document.head.appendChild(style);

  function onScroll() {
    var h = document.documentElement;
    var max = h.scrollHeight - h.clientHeight;
    fxProgress();
    /* 水印视差：小幅移动 */
    var hero = document.querySelector('.hero');
    if (hero) {
      var rect = hero.getBoundingClientRect();
      if (rect.bottom > 0 && rect.top < innerHeight) {
        var yOff = Math.round((innerHeight - rect.top) * 0.04);
        hero.style.setProperty('--fx-watermark', yOff + 'px');
      }
    }
  }
  var ticking = false;
  window.addEventListener('scroll', function () {
    if (!ticking) { ticking = true; requestAnimationFrame(function () { ticking = false; onScroll(); }); }
  }, { passive: true });
  onScroll();
  /* 把水印的 transform 接上 */
  var heroCss = document.createElement('style');
  heroCss.textContent = '.hero::after{transform:translateY(var(--fx-watermark,0))}';
  document.head.appendChild(heroCss);

  /* 跑马灯内容（真实演示数据语义，静态文字） */
  var ITEMS = [
    ['★★★★★', '一食堂 红烧肉', '4.55'],
    ['★★★★★', '一食堂 珍珠奶茶', '4.60'],
    ['★★★★☆', '二食堂 麻辣烫', '4.40'],
    ['★★★★★', '二食堂 轻食鸡胸沙拉', '4.45'],
    ['★★★★☆', '三食堂 砂锅米线', '4.20'],
    ['★★★★☆', '后街 烤冷面', '4.05'],
    ['★★★★☆', '三食堂 烧腊双拼饭', '4.30']
  ];
  var ticker = document.createElement('div');
  ticker.className = 'fx-ticker';
  var track = document.createElement('div');
  track.className = 'fx-track';
  function buildTickerItems() {
    var frag = document.createDocumentFragment();
    for (var k = 0; k < 2; k++) {
      for (var i = 0; i < ITEMS.length; i++) {
        var it = ITEMS[i];
        var el = document.createElement('span');
        el.className = 'fx-item';
        el.innerHTML = '<i>//</i><b>' + it[0] + '</b> ' + it[1] + ' <span style="color:#8F8F8A">' + it[2] + '</span>';
        frag.appendChild(el);
      }
    }
    track.appendChild(frag);
  }
  buildTickerItems();
  ticker.appendChild(track);
  /* 插入到第一个 .screen 的 .hero 之后 */
  var firstHero = document.querySelector('.screen .hero');
  if (firstHero && firstHero.parentNode) {
    firstHero.parentNode.insertBefore(ticker, firstHero.nextSibling);
    /* 滚动提示 */
    var cue = document.createElement('div');
    cue.className = 'fx-scroll-cue';
    cue.textContent = 'SCROLL';
    firstHero.appendChild(cue);
    window.addEventListener('scroll', function () {
      if (scrollY > 120) cue.style.opacity = '0';
    }, { passive: true });
  }

  /* 后台：每个 admin-main 顶部插入一条小滑屏提示 */
  var IS_MERCHANT = document.body.getAttribute('data-role') === 'merchant';
  var ADMIN_TIPS = IS_MERCHANT ? {
    '01': '商家提示：今日 3 条评价待回复 / 2 个拼单待接单 // 先接拼单，再回评价',
    '02': '库存提示：售罄会实时同步前台；低库存菜品建议 11:30 前补货',
    '03': '回复提示：只回复本窗口评价；不引导删评、不承诺返现，食安问题走投诉流程',
    '04': '拼单提示：接单后开始备餐；成团/到点自动提醒，完成后凭取餐码取餐',
    '05': '预约提示：12:00 时段余 6 号；13:00 后空余多，可引导错峰取餐',
    '06': '套餐提示：学生套餐由平台审核后展示；不涉及线上支付与代收钱',
    '07': '食安提示：今日留样 96/96；留样 48 小时，到期自动提醒清理',
    '08': '数据提示：每日 02:00 生成快照；高峰 12:00–12:40，建议增加备餐人手'
  } : {
    '13': '超时提醒：2 条凭证 >24h · 1 条举报 >12h // 先处理超时项，再处理新提交',
    '14': '审核提示：凭证编号格式 DD-YYYYMMDD-XXX；金额与窗口参考价一致才可通过',
    '15': '审核提示：举报需在 24h 内首次响应；人身攻击类优先处理，处理结果同步站内信',
    '16': '档案提示：课程 / 窗口改名不会删除历史评价；学期切换前请先归档旧数据',
    '17': '信誉提示：扣分与禁评需填写依据；申诉复核由管理员在 48h 内完成',
    '18': '报表提示：每日 02:00 生成快照；导出包含评价明细与操作日志，敏感字段自动脱敏',
    '21': '审核提示：失物/二手/活动/公告统一先审后发；通过进入前台，驳回填原因并通知作者',
    '22': '发布提示：公告发布即写 publish_at 并推送订阅用户；活动名额满返回 409，结束后可签到'
  };
  var adminMain = document.querySelector('.admin-main');
  if (adminMain) {
    var adminCss = document.createElement('style');
    adminCss.textContent = [
      '.fx-admin-tip{position:relative;overflow:hidden;height:30px;background:#191919;color:#D9D9D3;margin:0 0 14px;display:flex;align-items:center;font-family:"Cascadia Mono","Consolas",monospace;font-size:10.5px;letter-spacing:.5px}',
      '.fx-admin-tip::before{content:"";position:absolute;left:0;top:0;bottom:0;width:3px;background:#FFE81A;z-index:1}',
      '.fx-admin-tip .fx-track{display:flex;white-space:nowrap;will-change:transform;animation:fx-admin-marquee 32s linear infinite}',
      '.fx-admin-tip:hover .fx-track{animation-play-state:paused}',
      '.fx-admin-tip .fx-item{padding:0 22px;display:inline-flex;align-items:center;gap:5px}',
      '.fx-admin-tip .fx-item b{color:#FFE81A;font-weight:600;letter-spacing:1px}',
      '.fx-admin-tip .fx-item i{font-style:normal;color:#FFE81A;margin-right:2px}',
      '@keyframes fx-admin-marquee{from{transform:translateX(0)}to{transform:translateX(-50%)}}'
    ].join('\n');
    document.head.appendChild(adminCss);
    var screen = adminMain.closest ? adminMain.closest('.screen') : null;
    var numEl = screen ? screen.querySelector('.screen-tag .num') : null;
    var num = numEl ? numEl.textContent.trim() : '';
    var msg = ADMIN_TIPS[num] || '全链路运营提示：凭证 → 评价 → 贴吧 → 菜单，所有操作留痕。';
    var bar = document.createElement('div');
    bar.className = 'fx-admin-tip';
    var trackEl = document.createElement('div');
    trackEl.className = 'fx-track';
    var frag = document.createDocumentFragment();
    for (var k = 0; k < 2; k++) {
      var it = document.createElement('span');
      it.className = 'fx-item';
      it.innerHTML = '<i>//</i><b>ADMIN TIP</b> ' + msg;
      frag.appendChild(it);
    }
    trackEl.appendChild(frag);
    bar.appendChild(trackEl);
    adminMain.insertBefore(bar, adminMain.firstChild);
  }

  /* 渐显：按区块收集元素并观察 */
  var targets = [];
  document.querySelectorAll('.screen').forEach(function (screen) {
    screen.querySelectorAll('.hero-copy, .hero-side, .sec-head, .cards > *, .grid > *, .review-card, .quote-box, .profile-hero, .kpi, .panel, .admin-title').forEach(function (el) {
      if (el.classList.contains('fx-reveal')) return;
      el.classList.add('fx-reveal');
      targets.push(el);
    });
  });
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (en.isIntersecting) { en.target.classList.add('in'); io.unobserve(en.target); }
      });
    }, { root: null, rootMargin: '0px 0px -8% 0px', threshold: 0.08 });
    targets.forEach(function (el) { io.observe(el); });
  } else {
    targets.forEach(function (el) { el.classList.add('in'); });
  }

  /* 数字滚动（hero-meta 中的统计） */
  var nums = document.querySelectorAll('.hero-meta b.tnum');
  nums.forEach(function (el) {
    var raw = el.textContent.replace(/,/g, '');
    var end = parseInt(raw, 10);
    if (isNaN(end)) return;
    var started = false;
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (!en.isIntersecting || started) return;
        started = true;
        var t0 = null, dur = 900;
        function step(t) {
          if (!t0) t0 = t;
          var p = Math.min(1, (t - t0) / dur);
          var val = Math.round(end * (0.2 + 0.8 * p));
          el.textContent = val.toLocaleString('en-US');
          if (p < 1) requestAnimationFrame(step);
        }
        requestAnimationFrame(step);
        observer.disconnect();
      });
    }, { threshold: 0.4 });
    observer.observe(el);
  });

  /* ===== 右侧页码轨道 + 回到顶部 ===== */
  var moreCss = document.createElement('style');
  moreCss.textContent = [
    '.fx-rail{position:fixed;right:14px;top:50%;transform:translateY(-50%);display:flex;flex-direction:column;gap:1px;z-index:9990;font-family:"Cascadia Mono","Consolas",monospace;font-size:9.5px;letter-spacing:.6px}',
    '.fx-rail a{display:flex;align-items:center;justify-content:center;width:28px;height:22px;color:#9A9A95;background:rgba(246,245,241,.82);backdrop-filter:blur(4px);text-decoration:none;transition:background .16s,color .16s}',
    '.fx-rail a:hover{color:#191919;background:#EFEFEA}',
    '.fx-rail a.on{color:#191919;background:#FFE81A;font-weight:700;animation:fxRailPulse .6s ease-out}',
    '@keyframes fxRailPulse{0%{box-shadow:0 0 0 0 rgba(255,232,26,.65)}100%{box-shadow:0 0 0 9px rgba(255,232,26,0)}}',
    '.fx-top{position:fixed;left:16px;bottom:16px;z-index:9990;display:inline-flex;align-items:center;gap:8px;padding:9px 12px;background:#191919;color:#FFE81A;font:600 9.5px "Cascadia Mono","Consolas",monospace;letter-spacing:1.4px;cursor:pointer;opacity:0;pointer-events:none;transition:opacity .2s,transform .2s;transform:translateY(6px)}',
    '.fx-top.show{opacity:1;pointer-events:auto;transform:none}',
    '.fx-top::before{content:"";width:6px;height:16px;background:#FFE81A;clip-path:polygon(0 0,25% 0,25% 100%,0 100%)}',
    '@media (max-width:820px){.fx-rail{display:none}}'
  ].join('\n');
  document.head.appendChild(moreCss);

  var screens = Array.prototype.slice.call(document.querySelectorAll('.screen'));
  if (screens.length) {
    var rail = document.createElement('nav');
    rail.className = 'fx-rail';
    rail.setAttribute('aria-label', '页面索引');
    var links = [];
    screens.forEach(function (sc) {
      var numEl = sc.querySelector('.screen-tag .num');
      var label = numEl ? numEl.textContent.trim() : '';
      var a = document.createElement('a');
      a.textContent = label || '\u00b7';
      a.href = 'javascript:;';
      a.addEventListener('click', function (e) {
        e.preventDefault();
        sc.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
      rail.appendChild(a);
      links.push({ el: sc, a: a });
    });
    document.body.appendChild(rail);
    var railTick = false;
    function railUpdate() {
      var y = scrollY + innerHeight * 0.35;
      var cur = null;
      links.forEach(function (it) { if (it.el.offsetTop <= y) cur = it; });
      links.forEach(function (it) { it.a.classList.toggle('on', it === cur); });
      var curId = cur ? cur.el.id : '';
      document.querySelectorAll('.demo .links a').forEach(function (a) { a.classList.toggle('on', a.getAttribute('href') === '#' + curId); });
    }
    window.addEventListener('scroll', function () {
      if (!railTick) { railTick = true; requestAnimationFrame(function () { railTick = false; railUpdate(); }); }
    }, { passive: true });
    railUpdate();
  }

  var topBtn = document.createElement('div');
  topBtn.className = 'fx-top';
  topBtn.textContent = 'TOP';
  topBtn.title = '回到顶部';
  topBtn.addEventListener('click', function () { window.scrollTo({ top: 0, behavior: 'smooth' }); });
  document.body.appendChild(topBtn);
  window.addEventListener('scroll', function () {
    topBtn.classList.toggle('show', scrollY > 600);
  }, { passive: true });

})();