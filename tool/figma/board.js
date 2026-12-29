// Add a separate board beside the iOS designs. Existing frames are never edited.
async function drawBoard(boardName, draw, newColors = []) {
  const page = figma.currentPage;
  const reference = page.children.find(n => n.name === 'SPRIT  /  iOS 27 · 화면과 색상');
  if (page.name !== 'UI Design' || (!reference && !page.children.some(n => n.name === 'SPRIT 1.1 업데이트'))) {
    throw Error('SPRIT 파일의 UI Design 페이지에서 실행하세요.');
  }
  const prior = page.children.find(n => n.name === boardName);
  function select(n) {
    page.selection = [n];
    figma.viewport.scrollAndZoomIntoView([n]);
    figma.closePlugin(boardName + '  ·  ' + n.id);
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
  if (newColors.length && !group) throw Error('SPRIT 색상 컬렉션을 확인하세요.');
  const lightMode = group && group.modes.find(m => m.name === 'Light');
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
  const x = reference ? reference.x : Math.max(...page.children.map(n=>n.x+n.width))+140;
  const y = reference ? Math.max(...page.children.filter(n=>n.x<x+1340 && n.x+n.width>x).map(n=>n.y+n.height))+160 : 0;
  const board = frame(page, boardName, x, y, 1320, 830, 'surface/canvas', 32);
  const added = [];
  try {
    for (const key of newColors) {
      if (!lightMode) throw Error('Light 모드를 확인하세요.');
      const rgb = figma.util.rgb(palette[key]);
      if (colors[key]) {
        const value = colors[key].valuesByMode[lightMode.modeId];
        if (!value || value.a !== 1 || ['r','g','b'].some(k => Math.round(value[k]*255) !== Math.round(rgb[k]*255))) {
          throw Error(key + ' 기존 변수와 색상이 다릅니다.');
        }
        continue;
      }
      const v = figma.variables.createVariable(key, group, 'COLOR');
      added.push(v);
      v.setValueForMode(lightMode.modeId, rgb);
      v.description = 'Flutter · ColorSet.' + key.replace(/\/(.)/g, (_, c) => c.toUpperCase());
      colors[key] = v;
    }
    draw({ board, frame, text, paint, ink, paper, sub, accent, mint, light, dark });
    select(board);
  } catch (err) {
    board.remove();
    for (const v of added) v.remove();
    throw err;
  }
}
