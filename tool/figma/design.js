// One-time, additive migration for SPRIT. The export-only build omits this file.
async function drawBoard(variables, created) {
  const page = figma.currentPage;
  const name = 'SPRIT  /  iOS 27 · 화면과 색상';
  if (page.children.some((n) => n.name === name)) throw Error('이미 디자인 영역이 있습니다.');
  const family = (await figma.listAvailableFontsAsync()).map((f) => f.fontName);
  const fonts = [];
  for (const weights of [['Regular'], ['Medium', 'Regular'], ['SemiBold', 'Semi Bold', 'Bold'], ['Bold']]) {
    let font;
    for (const face of ['IBM Plex Sans KR', 'IBM Plex Sans Korean', 'Noto Sans KR']) {
      for (const style of weights) {
        font = family.find((f) => f.family === face && f.style === style);
        if (font) break;
      }
      if (font) break;
    }
    if (!font) throw Error('IBM Plex Sans KR 폰트를 확인하세요.');
    await figma.loadFontAsync(font);
    fonts.push(font);
  }
  const canvas = 'surface/canvas',
    paper = 'surface/card',
    control = 'surface/control',
    tint = 'surface/selected',
    border = 'border/subtle',
    ink = 'text/primary',
    body = 'text/body',
    sub = 'text/secondary',
    link = 'text/action',
    dark = 'text/onMint',
    mint = 'action/primary',
    timer = 'action/timer',
    red = 'action/destructive',
    success = 'status/success',
    warn = 'status/warning';
  const old = '#BABABA',
    faint = '#D9D9D9';
  function paint(k, opacity = 1) {
    const raw = { type: 'SOLID', color: figma.util.rgb(palette[k] || k), opacity };
    return variables[k] ? figma.variables.setBoundVariableForPaint(raw, 'color', variables[k]) : raw;
  }
  function place(parent, n, label, x, y, w, h) {
    parent.appendChild(n);
    n.name = label;
    n.x = x;
    n.y = y;
    if (w) n.resize(w, h);
    return n;
  }
  function box(p, label, x, y, w, h, c, r = 0, component = false) {
    const n = place(p, component ? figma.createComponent() : figma.createFrame(), label, x, y, w, h);
    n.fills = c ? [paint(c)] : [];
    n.cornerRadius = r;
    n.clipsContent = false;
    return n;
  }
  function line(p, x, y, w) {
    return box(p, '구분선', x, y, w, 1, border);
  }
  function shadow(n, glass = false) {
    const effects = [
      {
        type: 'DROP_SHADOW',
        visible: true,
        blendMode: 'NORMAL',
        color: { r: 0.04, g: 0.18, b: 0.22, a: glass ? 0.12 : 0.055 },
        offset: { x: 0, y: glass ? 4 : 2 },
        radius: glass ? 16 : 8,
        spread: 0,
      },
    ];
    if (glass) {
      effects.push({ type: 'BACKGROUND_BLUR', visible: true, radius: 24 });
      n.fills = [paint(paper, 0.91)];
      n.strokes = [paint(border, 0.85)];
      n.strokeWeight = 1;
    }
    n.effects = effects;
    return n;
  }
  function txt(p, s, x, y, size = 15, c = ink, weight = 1, w, align = 'LEFT', lh) {
    const n = figma.createText();
    p.appendChild(n);
    n.fontName = fonts[weight];
    n.fontSize = size;
    n.lineHeight = { unit: 'PIXELS', value: lh || Math.ceil(size * 1.4) };
    n.characters = s;
    n.name = s.split('\n')[0].slice(0, 36);
    n.fills = [paint(c)];
    if (w) {
      n.textAutoResize = 'HEIGHT';
      n.resize(w, n.height);
      n.textAlignHorizontal = align;
    }
    n.x = x;
    n.y = y;
    return n;
  }
  function center(p, s, x, y, w, h, size = 15, c = ink, weight = 2) {
    return txt(p, s, x, y + (h - Math.ceil(size * 1.4)) / 2, size, c, weight, w, 'CENTER');
  }
  const bitmap = {};
  function icon(p, id, x, y, w, c, h = w) {
    if (!assets[id]) throw Error('Missing ' + id);
    if (!assets[id].startsWith('<')) {
      if (!bitmap[id]) bitmap[id] = figma.createImage(figma.base64Decode(assets[id])).hash;
      const n = place(p, figma.createRectangle(), id, x, y, w, h);
      n.fills = [{ type: 'IMAGE', scaleMode: 'FIT', imageHash: bitmap[id] }];
      return n;
    }
    const n = figma.createNodeFromSvg(assets[id]);
    p.appendChild(n);
    n.name = id;
    n.rescale(Math.min(w / n.width, h / n.height));
    n.x = x + (w - n.width) / 2;
    n.y = y + (h - n.height) / 2;
    if (c)
      for (const v of n.findAll((a) => a.type === 'VECTOR' || a.type === 'RECTANGLE')) {
        if (v.fills.length) v.fills = [paint(c)];
        if (v.strokes.length) v.strokes = [paint(c)];
      }
    return n;
  }
  const bounds = page.children.map((n) => n.absoluteBoundingBox).filter(Boolean);
  const x0 = Math.ceil(Math.max(0, ...bounds.map((b) => b.x + b.width))) + 560;
  const y0 = Math.round(Math.min(...bounds.map((b) => b.y)));
  const board = box(page, name, x0, y0, 1912, 6500, '#E5EDF0', 36);
  created.push(board);
  const cols = [80, 530, 980, 1430];
  const head = box(board, '00  /  iOS 디자인 기준', 0, 0, 1912, 214, dark, 0);
  icon(head, 'app_bar_icon', 80, 48, 138, null, 36);
  txt(head, 'iOS 27    /    화면과 색상', 80, 103, 44, paper, 3);
  txt(head, '01     적용된 화면', 1180, 56, 18, paper, 2);
  txt(head, '02  –  05     개선 시안', 1180, 95, 18, paper, 2);
  txt(head, '06     공통 컨트롤과 색상 변수', 1180, 134, 18, paper, 2);
  function title(n, label, desc, y) {
    txt(board, n + '    ' + label, 80, y, 32, dark, 3);
    txt(board, desc, 792, y + 11, 17, body, 1, 1040, 'RIGHT');
  }
  const catalog = box(board, '06  /  재사용 컴포넌트', 80, 5528, 1752, 314, paper, 20);
  const components = {};
  function component(id, x, y, w, h, bg, r) {
    const n = box(catalog, id, x, y, w, h, bg, r, true);
    components[id] = n;
    return n;
  }
  function use(p, id, x, y) {
    const n = components[id].createInstance();
    return place(p, n, id, x, y);
  }
  const status = component('iOS / 상태 막대', 32, 25, 402, 54, null, 0);
  txt(status, '9:41', 58, 17, 16, ink, 3);
  box(status, 'Dynamic Island', 154, 12, 94, 30, '#000000', 16);
  for (let i = 0; i < 4; i++) box(status, '신호', 307 + i * 4, 29 - i * 3, 3, 4 + i * 3, ink, 1);
  const battery = box(status, '배터리', 336, 21, 24, 12, null, 3);
  battery.strokes = [paint(sub)];
  box(battery, '충전량', 2, 2, 20, 8, ink, 2);
  box(battery, '단자', 25, 4, 2, 4, sub, 1);
  const back = component('iOS / 뒤로', 462, 31, 44, 44, paper, 22);
  shadow(back, true);
  const chev = icon(back, 'right_arrow_grey', 10, 10, 24, ink);
  chev.rotation = 180;
  chev.x = 34;
  chev.y = 34;
  for (let i = 0; i < 4; i++) {
    const nav = component('탭 바 / ' + i, 32 + 432 * i, 103, 362, 64, paper, 32);
    shadow(nav, true);
    const labels = ['홈', '기록', '소셜', '내 서재'];
    const names = ['home_icon_grey', 'graph_icon_grey', 'social_icon_grey', 'bookmark_icon_grey'];
    labels.forEach((label, j) => {
      const x = 5 + 70.4 * (j >= 2 ? j + 1 : j);
      const target = box(nav, label, x, 5, 70.4, 54, i === j ? tint : null, 27);
      icon(target, names[j], 23, 6, 24, i === j ? link : ink, 23);
      center(target, label, 0, 30, 70, 18, 11, i === j ? link : ink, 2);
    });
    const timerButton = box(nav, '탭 전용 · 타이머', 158, 9, 46, 46, timer, 23);
    icon(timerButton, 'timer_icon', 11, 9, 24, dark, 28);
    nav.description = '슬라이드로 탭을 미리 보고 손을 뗄 때 이동합니다. 가운데 타이머는 탭할 때만 열립니다.';
  }
  for (const on of [true, false]) {
    const n = component('스위치 / ' + on, on ? 556 : 635, 39, 54, 28, on ? mint : '#C6CBD0', 14);
    box(n, '손잡이', on ? 23 : 3, 2, 28, 24, paper, 12);
  }
  function autoButton(n, label, c, size = 15) {
    n.layoutMode = 'HORIZONTAL';
    n.primaryAxisSizingMode = 'FIXED';
    n.counterAxisSizingMode = 'FIXED';
    n.primaryAxisAlignItems = 'CENTER';
    n.counterAxisAlignItems = 'CENTER';
    txt(n, label, 0, 0, size, c, 2);
  }
  for (const [i, label, color, fg] of [
    [0, '기본', mint, dark],
    [1, '보조', control, body],
    [2, '선택', tint, link],
    [3, '삭제', paper, red],
  ]) {
    const n = component('버튼 / ' + label, 32 + i * 302, 214, 278, 46, color, 10);
    autoButton(n, ['독서 시작', '취소', '읽는 중  ⌄', '삭제하기'][i], fg);
  }
  const seg = component('세그먼트 / 2개', 738, 32, 342, 40, control, 20);
  box(seg, '선택 표시', 2, 2, 169, 36, paper, 18);
  center(seg, '일주일', 0, 0, 171, 40, 14);
  center(seg, '하루', 171, 0, 171, 40, 14, body, 1);
  txt(catalog, 'IBM Plex Sans KR', 1160, 34, 20, dark, 3);
  txt(catalog, '제목 20 / 본문 15 / 보조 13 / 탭 11', 1390, 40, 15, sub);
  txt(catalog, '탭 전환은 슬라이드, 타이머는 탭으로 실행', 1260, 225, 16, body);
  function btn(p, s, x, y, w = 342, type = '기본') {
    const n = use(p, '버튼 / ' + type, x, y);
    n.resize(w, 46);
    n.findOne((c) => c.type === 'TEXT').characters = s;
    return n;
  }
  function segment(p, labels, y, active = 0, x = 30, w = 342) {
    if (labels.length === 2) {
      const n = use(p, '세그먼트 / 2개', x, y);
      n.findAll((c) => c.type === 'TEXT').forEach((a, i) => {
        a.characters = labels[i];
        a.fills = [paint(i === active ? ink : body)];
      });
      if (active) {
        const f = n.detachInstance();
        f.findOne((c) => c.name === '선택 표시').x = 171;
      }
      return;
    }
    const f = box(p, '책 선택', x, y, w, 38, control, 19);
    labels.forEach((s, i) => {
      if (i === active) box(f, '선택', (i * w) / 3 + 2, 2, w / 3 - 4, 34, paper, 17);
      center(f, s, (i * w) / 3, 0, w / 3, 38, 13, i === active ? ink : body, i === active ? 2 : 1);
    });
  }
  function screen(row, col, tag, label, nav = -1, header = '') {
    const y = 330 + row * 1040,
      x = cols[col];
    txt(board, tag + '   /   ' + label, x, y, 18, body, 2);
    const n = shadow(box(board, tag + ' · ' + label, x, y + 40, 402, 874, canvas, 30));
    n.clipsContent = true;
    use(n, 'iOS / 상태 막대', 0, 0);
    if (header) {
      use(n, 'iOS / 뒤로', 16, 62);
      center(n, header, 65, 62, 272, 44, 17, ink, 2);
    }
    if (nav >= 0) use(n, '탭 바 / ' + nav, 20, 792);
    return n;
  }
  function card(p, y, height, label = '카드', x = 30, w = 342) {
    return shadow(box(p, label, x, y, w, height, paper, 14));
  }
  function cover(p, x, y, w, i = 0) {
    const n = box(p, '도서 표지', x, y, w, Math.round(w * 1.46), [dark, '#EBD6B4', '#374E70'][i], 3);
    const c = [paper, ink, paper][i];
    txt(n, ['조국의\n공부', '인간\n실격', '1984'][i], w * 0.1, w * 0.14, w * 0.244, c, 3);
    box(n, '장식선', w * 0.1, w * 0.97, w * 0.79, 1, c);
    txt(n, ['조국', '다자이 오사무', '조지 오웰'][i], w * 0.1, w * 1.1, w * 0.103, c);
  }
  function bookRow(n, y, i, title, detail, fg = sub) {
    const f = card(n, y, 96, title);
    cover(f, 14, 12, 49, i);
    txt(f, title, 80, 19, 16, ink, 2);
    txt(f, detail, 80, 52, 13, fg);
    icon(f, 'right_arrow_grey', 303, 36, 22, sub);
  }
  function heading(n, s) {
    txt(n, s, 30, 74, 24, ink, 3);
  }
  function grass(n, y, fg) {
    const f = card(n, y, 136, '64일간의 독서');
    for (let i = 0; i < 67; i++)
      box(
        f,
        '독서 일수',
        14 + Math.floor(i / 7) * 16,
        13 + (i % 7) * 16,
        13,
        13,
        i === 63 ? mint : 'chart/inactive',
        3
      );
    txt(f, '독서기록 1개 / 64일', 188, 14, 14, ink, 2);
    txt(f, '가장 많이 읽은 날', 188, 43, 12, body);
    txt(f, '1번 (4초)  ·  12월 27일', 188, 60, 12, fg);
    txt(f, '가장 적게 읽은 날', 188, 87, 12, body);
    txt(f, '1번 (4초)  ·  12월 27일', 188, 104, 12, fg);
  }
  function profile(n) {
    icon(n, 'default_profile', 30, 132, 92);
    txt(n, '스프릿', 145, 137, 22, ink, 3);
    txt(n, '매일 조금씩 읽어요', 145, 172, 14, sub);
    txt(n, '팔로워 12명  ·  팔로잉 8명', 145, 200, 14, body);
  }
  function row(n, s, value, y, option = 'arrow', h = 56) {
    txt(n, s, 16, y + (h - 22) / 2, 15, ink, 1);
    if (typeof option === 'boolean') use(n, '스위치 / ' + option, n.width - 69, y + (h - 28) / 2);
    else {
      if (value)
        txt(n, value, 102, y + (h - 21) / 2, 14, option ? link : body, 1, n.width - (option ? 140 : 118), 'RIGHT');
      if (option) icon(n, 'right_arrow_grey', n.width - 34, y + (h - 18) / 2, 18, sub);
    }
  }
  function sheet(n, titleText, h) {
    const shade = box(n, '배경', 0, 0, 402, 874, '#0C2028');
    shade.opacity = 0.32;
    const f = box(n, titleText, 8, 866 - h, 386, h, paper, 26);
    box(f, '손잡이', 170, 8, 46, 5, border, 3);
    txt(f, '취소', 20, 30, 15, body);
    center(f, titleText, 85, 23, 216, 36, 17);
    txt(f, '완료', 334, 30, 15, link, 2);
    return f;
  }
  title('01', '현재 적용된 화면', 'Flutter 본문과 iOS 공통 컨트롤   ·   402 × 874 pt   ·   예시 데이터', 250);
  const home = screen(0, 0, '01A', '홈', 0);
  icon(home, 'app_bar_icon', 30, 81, 69, null, 18);
  icon(home, 'hamburger_icon', 342, 74, 30, old);
  txt(home, '스프릿님이 읽고있는 책이에요 📚', 30, 130, 20, ink, 2);
  const search = box(home, '도서 검색', 30, 172, 90, 132, '#F4FAFB', 5);
  search.strokes = [paint(border)];
  center(search, '도서 검색', 0, 10, 90, 24, 13);
  center(search, '읽고있는 책 찾기', 0, 33, 90, 17, 10, sub);
  icon(search, '3d_magnifier', 8, 52, 74);
  cover(home, 130, 172, 90);
  for (const [i, label, d, asset] of [
    [0, '기록 추가하기', '이전에 읽은 책을\n기록으로 남기세요!', '3d_book'],
    [1, '독서 시작하기', '독서 타이머와 함께\n기록을 시작하세요!', '3d_clock'],
  ]) {
    const f = card(home, 328, 88, label, 30 + 177 * i, 165);
    txt(f, label, 14, 14, 16, ink, 2);
    txt(f, d, 14, 43, 11, '#969696');
    icon(f, asset, 110, 27, 44);
  }
  const banner = box(home, '공지 배너', 30, 430, 342, 60, tint, 10);
  txt(banner, '스프릿 1.0 리뉴얼 버전 출시', 14, 10, 14, ink, 2);
  txt(banner, '새롭게 개선된 UI와 편리해진 기능을 경험해보세요!', 14, 33, 11, body);
  box(home, '배너 인디케이터', 197, 501, 8, 8, old, 4);
  grass(home, 526, old);
  txt(home, '요즘 인기있는 책이에요 📖', 30, 678, 20, ink, 2);
  bookRow(home, 716, 1, '인간 실격', '다자이 오사무  ·  민음사', old);
  home.appendChild(home.findOne((n) => n.name === '탭 바 / 0'));
  function analytics(n, isNew) {
    heading(n, '기록');
    grass(n, 136, isNew ? sub : old);
    txt(n, '독서량 추세', 30, 301, 20, ink, 2);
    segment(n, ['일주일', '하루'], 340);
    const chart = card(n, 392, 333, '주간 독서 기록');
    txt(chart, '이번 주', 16, 17, 14, isNew ? sub : old);
    txt(chart, '4초', 16, 38, 24, ink, 3);
    for (let i = 0; i < 2; i++) {
      box(chart, '범례', 237, 30 + 17 * i, 7, 7, i ? 'chart/missed' : 'chart/achieved', 4);
      txt(chart, i ? '목표 달성 실패' : '목표 달성 성공', 250, 24 + 17 * i, 12, body);
    }
    box(chart, '일요일', 17, 81, 22, 93, 'chart/missed', 4);
    Array.from('일월화수목금토').forEach((d, i) => txt(chart, d, 21 + i * 48, 182, 13, isNew ? sub : faint));
    txt(chart, '독서 기록', 16, 213, 13, isNew ? sub : old);
    cover(chart, 16, 241, 49);
    txt(chart, '조국의 공부', 79, 242, 16, ink, 2);
    txt(chart, '조국 · 김영사', 79, 267, 12, sub);
    box(chart, '기록 길이', 79, 290, 245, 5, control, 3);
    txt(chart, '4초', 79, 299, 13, isNew ? sub : faint);
    txt(n, '그래프를 옆으로 밀면 다른 주의 기록을 볼 수 있어요.', 30, 736, 13, isNew ? sub : old);
  }
  analytics(screen(0, 1, '01B', '기록', 1), false);
  const social = screen(0, 2, '01C', '소셜', 2);
  heading(social, '소셜');
  icon(social, 'add_friend_icon', 342, 75, 27, ink);
  const spot = box(social, '독서 스팟', 30, 133, 342, 65, tint, 12);
  icon(spot, 'location_pin_icon', 14, 12, 34, link, 40);
  txt(spot, '독서 스팟 찾기 (Beta)', 59, 10, 16, ink, 2);
  txt(spot, '내 주변 독서하기 좋은 장소는?', 59, 35, 12, body);
  const map = box(spot, '지도 보기', 254, 14, 74, 37, mint, 8);
  center(map, '지도 보기', 0, 0, 74, 37, 13, paper);
  txt(social, '퀘스트', 30, 220, 20, ink, 2);
  const quest = card(social, 255, 86, '퀘스트', 30, 286);
  const thumb = box(quest, '얼리버드', 10, 10, 121, 66, link, 9);
  txt(thumb, '스프릿\n얼리버드 퀘스트', 9, 12, 14, paper, 3);
  txt(quest, '아침을 여는 독서', 144, 11, 15, ink, 2);
  txt(quest, '신청 마감까지', 144, 37, 12, sub);
  txt(quest, '0시간 0분 0초', 144, 54, 12, ink);
  txt(social, '게시물', 30, 369, 20, ink, 2);
  for (let i = 0; i < 2; i++) {
    const y = 410 + i * 194;
    icon(social, 'default_profile', 30, y, 30);
    txt(social, i ? '산책님이 독서를 시작했어요' : '책갈피님이 문구를 공유했어요', 70, y + 4, 14, body);
    const f = card(social, y + 40, 136, '독서 활동');
    cover(f, 15, 14, 41, i + 1);
    txt(f, i ? '1984' : '인간 실격', 68, 14, 16, ink, 2);
    txt(f, i ? '조지 오웰' : 'p. 11', 68, 39, 13, sub);
    txt(f, i ? '오늘의 독서 목표는 30분이에요.' : '마음에 남은 문장을 기록했어요.', 15, 81, 14, body);
    txt(f, '♥  1', 15, 106, 13, 'chart/missed');
    txt(f, '11개월 전', 260, 106, 12, old);
  }
  function library(n, modern) {
    heading(n, '내 서재');
    icon(n, 'setting_gear', 341, 77, 25, ink);
    profile(n);
    txt(n, '어디까지 읽었는지 알려드려요 🔖', 30, 251, 19, ink, 2);
    txt(n, '책갈피를 사용하려면 마지막 페이지를 입력해 주세요.', 30, 282, 12, modern ? sub : old);
    cover(n, 30, 312, 88);
    center(n, '마지막 기록', 30, 446, 88, 20, 14, sub);
    center(n, '10쪽', 30, 466, 88, 22, 15);
    txt(n, '나의 책 정보', 30, 514, 20, ink, 2);
    txt(n, '읽는 중인 책  ⌄', 157, 519, 14, modern ? link : sub);
    const item = card(n, 556, 150, '내 책');
    cover(item, 15, 18, 76);
    txt(item, '조국의 공부', 106, 25, 17, ink, 2);
    txt(item, '조국 · 김영사', 106, 54, 13, sub);
    txt(item, '독서 기록 1개', 106, 97, 14, body);
    if (modern) btn(item, '읽는 중   ⌄', 226, 84, 102, '선택');
    else center(box(item, '읽는 중', 229, 88, 96, 38, timer, 8), '읽는 중  ⌄', 0, 0, 96, 38, 14, paper);
    txt(n, '저장된 문구 (스크랩)', 30, 735, 18, ink, 2);
    txt(n, '모두보기  ›', 306, 740, 14, modern ? link : old);
  }
  library(screen(0, 3, '01D', '내 서재', 3), false);
  title(
    '02',
    '독서 기록과 분석',
    '책 필터와 목표 선택의 형태를 맞추고, 시간을 입력하는 버튼과 기록을 저장하는 버튼을 구분합니다.',
    1290
  );
  function readScreen(i) {
    const manual = i === 2;
    const n = screen(
      1,
      i,
      '02' + 'ABC'[i],
      ['시간 목표', '페이지 목표', '기록 추가'][i],
      -1,
      manual ? '기록 추가' : '독서 기록'
    );
    txt(n, manual ? '책을 선택해주세요 📕' : '읽을 책을 선택해주세요 📕', 30, 124, 20, ink, 2);
    if (manual) segment(n, ['읽는 중', '독서 전', '독서 후'], 166, 0, 30, 238);
    else {
      const pick = box(n, '책 선택', 30, 166, 234, 38, control, 19);
      box(pick, '선택', 2, 2, 115, 34, paper, 17);
      center(pick, '읽는 중인 책', 0, 0, 117, 38, 13);
      center(pick, '읽을 책 목록', 117, 0, 117, 38, 13, body, 1);
    }
    txt(n, '직접 검색  ›', 287, 175, 14, link, 2, 85, 'RIGHT');
    cover(n, 30, 222, 85);
    cover(n, 128, 222, 85, 1);
    const selected = box(n, '선택한 도서', 27, 219, 91, 130, null, 6);
    selected.strokes = [paint(link)];
    selected.strokeWeight = 2;
    const badge = box(n, '선택됨', 96, 207, 28, 28, link, 14);
    center(badge, '✓', 0, 0, 28, 28, 16, paper);
    let y = 379;
    if (manual) {
      txt(n, '독서 날짜와 시간 ⏰', 30, y, 19, ink, 2);
      const time = card(n, y + 36, 100, '독서 일시');
      row(time, '독서 날짜', '12월 27일', 0, 'arrow', 50);
      line(time, 16, 50, 310);
      row(time, '시작 시간', '오후 6시 30분', 50, 'arrow', 50);
      y += 154;
    }
    txt(n, manual ? '독서량을 입력해주세요 ✨' : '목표 독서량을 설정해주세요 ✨', 30, y, 19, ink, 2);
    segment(n, ['시간 기준', '페이지 수 기준'], y + 36, i === 1 ? 1 : 0);
    const f = card(n, y + 88, manual ? 130 : 174, '독서량');
    if (manual) {
      txt(f, '독서 시간', 16, 23, 14, sub);
      txt(f, '30분', 16, 45, 24, ink, 3);
      txt(f, '초기화', 16, 90, 14, link, 2);
      ['+ 5분', '+ 15분', '+ 30분', '+ 1시간'].forEach((s, j) =>
        btn(f, s, 120 + (j % 2) * 106, 14 + Math.floor(j / 2) * 55, 100, '보조')
      );
      btn(n, '독서 기록 추가', 30, 775);
    } else {
      if (i === 1) {
        for (const [j, a, b] of [
          [0, '목표 독서량', '20쪽'],
          [1, '시작 페이지', '11쪽'],
        ]) {
          txt(f, a, 14, 22 + j * 52, 15, ink);
          center(box(f, b, 180, 10 + j * 52, 148, 43, control, 9), b, 0, 0, 148, 43, 16, ink);
        }
      } else {
        row(f, '목표 시간', '30분', 7, 'arrow');
        line(f, 16, 66, 310);
        txt(f, '독서가 끝나면 타이머를 멈춰주세요.', 16, 85, 14, sub);
      }
      btn(f, '독서 시작', 14, 116, 314);
    }
  }
  [0, 1, 2].forEach(readScreen);
  analytics(screen(1, 3, '02D', '그래프 보조 글자', 1), true);
  title('03', '서재와 편집', '책 한 권은 바로 선택하고, 여러 항목을 바꾸는 작업은 시트에서 완료합니다.', 2330);
  const menu = screen(2, 0, '03A', '책 상태 메뉴', 3);
  library(menu, true);
  const popup = shadow(box(menu, 'UIMenu · 단일 선택', 126, 470, 246, 156, paper, 20), true);
  ['앞으로 읽을 책', '읽는 중인 책', '모두 읽은 책'].forEach((t, i) => {
    txt(popup, t, 44, 14 + i * 52, 16, ink);
    if (i < 2) line(popup, 12, 52 + i * 52, 222);
  });
  txt(popup, '✓', 15, 66, 16, link, 2);
  for (let i = 1; i < 3; i++) {
    const n = screen(2, i, i === 1 ? '03B' : '03C', i === 1 ? '표시할 책 필터' : '서재 순서 변경', 3);
    library(n, true);
    const order = i === 2,
      f = sheet(n, order ? '서재 순서 변경' : '표시할 책', order ? 386 : 330);
    txt(f, order ? '손잡이를 끌어 순서를 바꿔보세요.' : '표시할 상태를 모두 선택하세요.', 24, 77, 14, sub);
    const options = order
      ? ['책갈피', '나의 책 정보', '저장된 문구 (스크랩)', '독후감']
      : ['앞으로 읽을 책', '읽는 중인 책', '모두 읽은 책'];
    options.forEach((t, j) => {
      txt(f, t, 24, 128 + j * 60, 16, ink);
      if (order) icon(f, 'hamburger_icon', 330, 125 + j * 60, 26, sub);
      else {
        const mark = box(f, '선택 상태', 328, 127 + j * 60, 24, 24, j === 1 ? link : paper, 7);
        if (j === 1) center(mark, '✓', 0, 0, 24, 24, 15, paper);
        else mark.strokes = [paint(sub)];
      }
      if (j !== options.length - 1) line(f, 24, 171 + j * 60, 338);
    });
  }
  const edit = screen(2, 3, '03D', '독후감 편집', -1, '독후감');
  bookRow(edit, 123, 1, '인간 실격', '다자이 오사무  ·  민음사');
  const editor = sheet(edit, '독후감 수정', 620);
  const field = box(editor, '본문 입력', 20, 84, 346, 440, canvas, 12);
  txt(
    field,
    '처음 읽었을 때와 다른 문장이 남았다.\n다음에 읽을 때는 어떤 장면이 먼저 떠오를까?',
    16,
    18,
    15,
    body,
    1,
    314,
    'LEFT',
    25
  );
  txt(editor, '인간 실격', 22, 548, 14, sub);
  title(
    '04',
    '검색과 소셜',
    '검색 전과 결과 없음을 구분하고, 상세 화면의 주요 버튼은 본문을 가리지 않도록 분리합니다.',
    3370
  );
  const find = screen(3, 0, '04A', '검색 전', -1, '도서 검색');
  const query = shadow(box(find, '검색창', 30, 122, 286, 46, paper, 23), true);
  txt(query, '제목, 저자 또는 ISBN 검색', 21, 12, 15, sub);
  icon(find, 'barcode_icon', 336, 130, 30);
  icon(find, '3d_magnifier', 147, 289, 108);
  center(find, '어떤 책을 찾고 있나요?', 22, 410, 358, 40, 19);
  center(find, '책 제목을 입력하거나 바코드를 스캔해 보세요.', 15, 452, 372, 25, 14, sub, 1);
  const detail = screen(3, 1, '04B', '도서 상세', -1, '상세 정보');
  cover(detail, 143, 123, 116, 1);
  center(detail, '인간 실격', 30, 309, 342, 30, 21);
  center(detail, '다자이 오사무  ·  민음사', 30, 346, 342, 20, 14, sub, 1);
  btn(detail, '읽을 예정이에요', 30, 387, 166, '보조');
  btn(detail, '이미 읽었어요', 206, 387, 166, '보조');
  const info = card(detail, 456, 282, '도서 정보');
  txt(info, '도서 정보', 18, 18, 18, ink, 2);
  txt(info, '출판사     민음사\n출판일     2004년 5월 15일', 18, 56, 14, body, 1, 300, 'LEFT', 23);
  line(info, 18, 121, 306);
  txt(info, '리뷰', 18, 141, 17, ink, 2);
  txt(info, '모두보기  ›', 248, 143, 14, link, 2);
  txt(info, '도서 소개', 18, 190, 17, ink, 2);
  txt(
    info,
    '자신과 타인 사이의 거리를 고민하는 인물의\n이야기가 세 편의 수기로 이어집니다.',
    18,
    222,
    14,
    body,
    1,
    306,
    'LEFT',
    22
  );
  const footer = box(detail, '고정 하단 · 본문 밖', 0, 762, 402, 112, paper);
  line(footer, 0, 0, 402);
  btn(footer, '독서 시작하기', 30, 20);
  const follow = screen(3, 2, '04C', '팔로잉 관리', -1, '팔로잉');
  ['산책', '책갈피', '오후의 서재', '기록하는 사람'].forEach((s, i) => {
    const y = 137 + i * 85;
    icon(follow, 'default_profile', 30, y, 48);
    txt(follow, s, 92, y + 1, 16, ink, 2);
    txt(follow, '함께 읽는 친구', 92, y + 26, 13, sub);
    btn(follow, '팔로잉  ⌄', 268, y + 1, 104, '선택');
    line(follow, 30, y + 66, 342);
  });
  const un = shadow(box(follow, '팔로우 관리', 163, 186, 209, 60, paper, 19), true);
  center(un, '팔로우 해제', 0, 0, 209, 60, 16, red);
  const done = screen(3, 3, '04D', '마감된 퀘스트', -1, '퀘스트');
  txt(done, '아침을 여는 독서', 30, 145, 23, ink, 3);
  txt(done, '얼리버드 퀘스트', 30, 186, 15, sub);
  const dates = card(done, 244, 202, '퀘스트 일정');
  txt(dates, '퀘스트 일정', 16, 16, 19, ink, 2);
  row(dates, '시작일', '2024년 10월 30일', 52, false, 46);
  row(dates, '종료일', '2024년 11월 28일', 98, false, 46);
  row(dates, '진행 기간', '30일', 144, false, 46);
  const mission = card(done, 466, 100, '퀘스트 미션');
  txt(mission, '퀘스트 미션', 16, 15, 19, ink, 2);
  txt(mission, '30일 동안 아침에 10분씩 책을 읽어요.', 16, 53, 15, body);
  const end = box(done, '종료 상태', 0, 705, 402, 169, paper, 22);
  txt(end, '종료된 퀘스트예요', 30, 26, 18, ink, 2);
  txt(end, '참여 1명', 301, 30, 14, sub);
  center(box(end, '신청 불가', 30, 72, 342, 48, control, 10), '모집 마감', 0, 0, 342, 48, 16, body);
  title('05', '설정과 계정', '읽기 전용 정보와 편집 가능한 항목을 나누고, 저장하는 동작은 하나만 둡니다.', 4410);
  function group(n, y, s, items) {
    txt(n, s, 34, y, 14, sub, 2);
    const f = card(n, y + 31, items.length * 56, s);
    items.forEach(([key, val, kind], i) => {
      row(f, key, val, i * 56, kind);
      if (i) line(f, 16, i * 56, 310);
    });
  }
  const notif = screen(4, 0, '05A', '알림 설정', -1, '알림 설정');
  group(notif, 135, '독서 알림', [
    ['독서 리포트', '', true],
    ['독서 시간 알림', '', true],
    ['시간 설정', '오후 8시', 'arrow'],
  ]);
  group(notif, 366, '리마인드 알림', [
    ['문구 리마인드', '', true],
    ['문구 선택', '2개', 'arrow'],
  ]);
  group(notif, 541, '퀘스트 알림', [
    ['새로운 퀘스트 정보', '', true],
    ['퀘스트 마감 알림', '', false],
    ['퀘스트 진행 상황', '', true],
  ]);
  const reminder = screen(4, 1, '05B', '리마인드 문구', -1, '문구 선택');
  txt(reminder, '100자 이내 문구를 선택할 수 있어요.', 30, 139, 15, body);
  txt(reminder, '전체 선택', 299, 139, 14, link, 2);
  [
    '처음 읽었을 때와 다른 문장이 남았다.',
    '다음 장을 펼치기 전에 잠시 멈췄다.',
    '나의 하루를 기록해 보기로 했다.',
  ].forEach((s, i) => {
    const n = card(reminder, 188 + 107 * i, 96, '문구');
    txt(n, ['인간 실격', '1984', '조국의 공부'][i], 15, 16, 16, ink, 2);
    txt(n, s, 15, 52, 13, body);
    use(n, '스위치 / ' + (i < 2), 274, 30);
  });
  txt(reminder, '선택한 문구는 일주일에 최대 두 번 발송돼요.', 30, 526, 14, sub);
  btn(reminder, '2개 문구 적용하기', 30, 766);
  function account(n) {
    group(n, 146, '계정', [
      ['닉네임', '스프릿', 'arrow'],
      ['로그인 방식', 'Apple', null],
      ['가입일', '2024년 1월 29일', null],
    ]);
    btn(n, '로그아웃', 30, 390, 342, '보조');
    center(n, '회원 탈퇴', 30, 730, 342, 44, 15, red);
  }
  account(screen(4, 2, '05C', '회원정보', -1, '회원정보'));
  const nick = screen(4, 3, '05D', '닉네임 변경', -1, '회원정보');
  account(nick);
  const shade = box(nick, '배경', 0, 0, 402, 874, '#0C2028');
  shade.opacity = 0.32;
  const alert = shadow(box(nick, '입력 알림', 52, 313, 298, 209, paper, 26), true);
  center(alert, '닉네임 변경', 0, 22, 298, 28, 18);
  center(alert, '사용할 닉네임을 입력하세요.', 0, 56, 298, 20, 14, body, 1);
  const input = box(alert, '닉네임 입력', 18, 88, 262, 42, canvas, 10);
  txt(input, '스프릿', 13, 10, 15, ink);
  btn(alert, '취소', 14, 149, 129, '보조');
  btn(alert, '변경', 155, 149, 129);
  title('06', '컨트롤과 색상', 'Figma Variables   /   SPRIT · iOS 27     →     Flutter   /   ColorSet', 5450);
  const swatches = box(board, '색상 변수  /  Light', 80, 5870, 1752, 548, paper, 20);
  txt(swatches, '앱에서 쓰는 색상', 32, 24, 23, ink, 3);
  txt(
    swatches,
    '보조 글자   #BABABA → #66727A     ·     흰색 위 대비   1.94 → 4.94',
    851,
    28,
    16,
    sub,
    1,
    868,
    'RIGHT'
  );
  Object.keys(palette).forEach((key, i) => {
    const x = 32 + (i % 3) * 569,
      y = 82 + Math.floor(i / 3) * 74;
    const sw = box(swatches, key, x, y, 52, 52, key, 11);
    sw.strokes = [paint(border)];
    sw.strokeWeight = 1;
    txt(swatches, key, x + 71, y + 1, 17, ink, 2);
    txt(swatches, 'ColorSet.' + key.replace(/\/(.)/g, (_, l) => l.toUpperCase()), x + 71, y + 28, 14, sub);
    txt(swatches, palette[key], x + 393, y + 14, 16, body);
  });
  page.selection = [board];
  figma.viewport.scrollAndZoomIntoView([board]);
}
