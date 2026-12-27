// Add a separate board beside the iOS designs. Existing frames are never edited.
async function drawWidgets() {
  const page = figma.currentPage;
  const boardName = 'SPRIT  /  07 · 실시간 독서와 위젯';
  const reference = page.children.find(n => n.name === 'SPRIT  /  iOS 27 · 화면과 색상');
  if (page.name !== 'UI Design' || (!reference && !page.children.some(n => n.name === 'SPRIT 1.1 업데이트'))) {
    throw Error('SPRIT 파일의 UI Design 페이지에서 실행하세요.');
  }
  const prior = page.children.find(n => n.name === boardName);
  function select(n) {
    page.selection = [n];
    figma.viewport.scrollAndZoomIntoView([n]);
    figma.closePlugin('SPRIT 위젯 시안  ·  ' + n.id);
  }
  if (prior) return select(prior);
  const fonts = (await figma.listAvailableFontsAsync()).map(f => f.fontName);
  const faces = [];
  for (const weight of ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    let found;
    for (const family of ['IBM Plex Sans KR', 'IBM Plex Sans Korean', 'Noto Sans KR']) {
      found = fonts.find(f => f.family === family && f.style === weight);
      if (found) break;
    }
    if (!found) found = faces[faces.length - 1];
    if (!found) throw Error('한글 글꼴을 확인하세요.');
    await figma.loadFontAsync(found);
    faces.push(found);
  }
  const colors = {};
  const group = (await figma.variables.getLocalVariableCollectionsAsync()).find(g => g.name === 'SPRIT · iOS 27');
  if (group) for (const id of group.variableIds) {
    const v = await figma.variables.getVariableByIdAsync(id);
    if (v && v.resolvedType === 'COLOR') colors[v.name] = v;
  }
  const paper = 'surface/card', ink = 'text/primary', sub = 'text/secondary',
    accent = 'text/action', mint = 'action/timer', light = 'surface/selected', dark = '#101B20';
  function paint(key) {
    const p = {type:'SOLID',color:figma.util.rgb(palette[key] || key)};
    return colors[key] ? figma.variables.setBoundVariableForPaint(p,'color',colors[key]) : p;
  }
  function frame(parent,name,x,y,w,h,fill,r=0) {
    const f=figma.createFrame();
    parent.appendChild(f);
    f.name=name; f.resize(w,h); f.x=x; f.y=y;
    f.fills=fill?[paint(fill)]:[]; f.cornerRadius=r;
    return f;
  }
  function text(p,s,x,y,sz,c=ink,weight=1) {
    const t=figma.createText();
    p.appendChild(t);
    t.fontName=faces[weight]; t.fontSize=sz; t.characters=s;
    t.name=s; t.fills=[paint(c)]; t.x=x; t.y=y;
    return t;
  }
  function mark(p,x,y,size,color) {
    const icon=figma.createNodeFromSvg(assets.book_icon.replace(/black/g,palette[color] || color));
    p.appendChild(icon); icon.name='SPRIT  /  책'; icon.resize(size*0.875,size);
    icon.x=x; icon.y=y;
  }
  function liveMark(parent) {
    const paused = parent.name === '일시정지 · 페이지 목표';
    const icon = figma.createNodeFromSvg(paused
      ? '<svg width="18" height="18" xmlns="http://www.w3.org/2000/svg"><path d="M4.5 3.5V14.5M13.5 3.5V14.5" stroke="' +
        palette[mint] + '" stroke-width="4.5" stroke-linecap="round"/></svg>'
      : assets.sprit_mark);
    parent.appendChild(icon);
    icon.name = paused ? 'SPRIT  /  일시정지' : 'SPRIT  /  심볼';
    icon.rescale(17 / icon.width);
    const [x, y] = ({'축소':[14,10.5], '최소':[10.5,10.5], '확장':[27,21]})[parent.name] || [18,18.5];
    icon.x = x;
    icon.y = y;
    return icon;
  }
  const x = reference ? reference.x : Math.max(...page.children.map(n=>n.x+n.width))+140;
  const y = reference ? Math.max(...page.children.filter(n=>n.x<x+1340 && n.x+n.width>x).map(n=>n.y+n.height))+160 : 0;
  const board=frame(page,boardName,x,y,1320,830,'surface/canvas',32);
  try {
    text(board,'SPRIT     /     iOS     07',52,39,16,accent,3);
    text(board,'실시간 독서와 위젯',52,70,34,ink,3);
    text(board,'진행 중인 독서',52,151,21,ink,2);
    text(board,'저장한 독서 기록',866,151,21,ink,2);
    const live = frame(board,'Live Activity',52,199,784,560,dark,26);
    const home = frame(board,'홈 화면 위젯',866,199,402,560,'#DCEDEF',26);
    text(live,'Dynamic Island',34,28,15,mint,2);
    const compact=frame(live,'축소',34,71,212,38,'#000000',20);
    liveMark(compact);
    text(compact,'24:16',154,8,15,mint,2);
    const minimal=frame(live,'최소',258,71,38,38,'#000000',19);
    liveMark(minimal);
    const expanded=frame(live,'확장',34,143,348,146,'#000000',40);
    liveMark(expanded);
    text(expanded,'24:16',259,16,19,mint,2);
    text(expanded,'아주 작은 습관의 힘',24,54,18,paper,2);
    text(expanded,'독서 중   ·   목표 30분',24,83,13,'#BAD0D4');
    frame(expanded,'목표',24,115,300,5,'#2D3C40',3);
    frame(expanded,'진행',24,115,243,5,mint,3);
    text(live,'잠금 화면  ·  알림 센터',408,28,15,mint,2);
    function lock(y,paused) {
      const p=frame(live,paused?'일시정지 · 페이지 목표':'독서 중 · 시간 목표',408,y,342,118,'#233238',25);
      liveMark(p);
      text(p,paused?'잠시 쉬는 중':'독서 중',43,17,13,mint,2);
      text(p,paused?'모순':'아주 작은 습관의 힘',18,43,17,paper,2);
      text(p,paused?'목표 20쪽   ·   11쪽부터':'목표 30분',18,70,13,'#C3D9DB');
      text(p,paused?'08:42':'24:16',241,37,25,mint,2);
      if (!paused) {
        frame(p,'목표',18,97,306,4,'#465C62',2);
        frame(p,'진행',18,97,247,4,mint,2);
      }
    }
    lock(71,false); lock(205,true);
    frame(live,'구분선',34,366,716,1,'#34484F');
    text(live,'시간 목표',34,397,16,paper,2);
    text(live,'경과 시간은 초 단위로 흐르고, 진행 막대는 목표를 채우면 멈춰요.',34,426,15,'#C3D9DB');
    text(live,'페이지 목표',34,470,16,paper,2);
    text(live,'목표 쪽수와 시작 페이지를 표시해요. 잠시 쉬는 동안에는 시간도 멈춰요.',34,499,15,'#C3D9DB');
    function chart(p,x,y,w,h) {
      const values=[18,42,0,19,0,25,32];
      for (let i=0;i<7;i++) {
        const cx=x+(i+0.5)*w/7;
        const height=Math.max(4,values[i]*h/42);
        frame(p,'일월화수목금토'[i]+'요일 '+values[i]+'분',cx-5,y+h-height,10,height,
          i===6?'action/filled':values[i]?mint:'surface/control',5);
        const label=text(p,'일월화수목금토'[i],0,y+h+5,11,i===6?accent:sub,i===6?3:1);
        label.x=cx-label.width/2;
      }
    }
    text(home,'소형   /   오늘의 독서',30,26,15,accent,2);
    const small=frame(home,'소형 · 기록 있음',30,62,164,164,paper,24);
    mark(small,16,17,16,accent); text(small,'오늘의 독서',39,15,13,accent,2);
    text(small,'32분',15,42,29,ink,3); chart(small,12,88,140,38);
    const empty=frame(home,'소형 · 빈 기록',208,62,164,164,paper,24);
    mark(empty,16,17,16,accent); text(empty,'오늘의 독서',39,15,13,accent,2);
    text(empty,'0분',15,42,29,ink,3);
    text(empty,'첫 기록을\n남겨보세요',16,95,14,sub,1);
    text(home,'중형   /   이번 주 독서',30,267,15,accent,2);
    const medium=frame(home,'중형 · 주간 요약',30,306,342,164,paper,24);
    mark(medium,17,20,16,accent); text(medium,'오늘의 독서',40,18,13,accent,2);
    text(medium,'32분',16,42,29,ink,3);
    text(medium,'이번 주  5일',17,96,12,sub);
    text(medium,'2시간 16분',17,117,16,ink,2);
    chart(medium,142,35,185,88);
    text(home,'일요일부터 토요일까지 저장한 시간을 합산해요.',30,501,14,sub);
    text(board,'SPRIT    ·    독서 중에는 실시간 현황으로, 기록을 마친 뒤에는 홈 화면 위젯으로 확인해요.',52,784,14,sub);
    select(board);
  } catch (err) {
    board.remove(); throw err;
  }
}
drawWidgets().catch(err => figma.closePlugin(String(err)));
