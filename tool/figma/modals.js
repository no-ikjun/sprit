drawBoard('SPRIT  /  08 · 모달과 작성 버튼', ({ board, frame, text, paint, ink, paper, sub, accent }) => {
  const primary = 'action/prominent', highContrast = 'action/filled', secondary = 'surface/control';
  function center(parent, label, y, size, color = ink, weight = 1) {
    const t = text(parent, label, 0, 0, size, color, weight);
    t.x = (parent.width - t.width) / 2;
    t.y = y - t.height / 2;
  }
  function action(parent, label, x, y, fill, size = 18) {
    const button = frame(parent, label, x, y, 153, 50, fill, 10);
    center(button, label, 25, size, fill === secondary ? 'text/body' : 'text/onFilled');
  }
  function dialog(parent, fill) {
    const modal = frame(parent, '독서 종료', 29, 42, 340, 254, paper, 22);
    center(modal, '독서 종료', 46, 20);
    center(modal, '총 독서 시간', 84, 14, sub);
    center(modal, '23분 7초', 116, 30, ink, 2);
    frame(modal, '독서 시간', 12, 161, 316, 6, secondary, 3);
    frame(modal, '선택한 시간', 12, 161, 244, 6, fill, 3);
    const thumb = frame(modal, '조절 핸들', 238, 152, 36, 24, paper, 12);
    thumb.effects = [{type:'DROP_SHADOW', color:{r:0,g:0,b:0,a:0.15}, offset:{x:0,y:2}, radius:7, visible:true, blendMode:'NORMAL'}];
    action(modal, '취소', 12, 192, secondary, 16);
    action(modal, '독서 종료', 175, 192, fill);
  }
  function write(parent, label, y) {
    const button = frame(parent, label, 0, y, 120, 40, paper, 14);
    const t = text(button, label, 10, 0, 15, accent);
    t.y = (40 - t.height) / 2;
    const icon = figma.createNodeFromSvg(assets.write);
    button.appendChild(icon);
    icon.name = '작성';
    icon.rescale(20 / icon.width);
    icon.x = t.x + t.width + 5;
    icon.y = (40 - icon.height) / 2;
    for (const path of icon.findAll(n => n.type === 'VECTOR')) path.fills = [paint(accent)];
    button.resize(icon.x + icon.width + 10, 40);
    button.x = (parent.width - button.width) / 2;
  }
  text(board, 'SPRIT     /     iOS     08', 48, 38, 16, accent, 3);
  text(board, '모달과 작성 버튼', 48, 70, 34, ink, 3);
  const panels = ['독서 종료', '대비 증가', '작성 버튼'].map((label, i) => {
    const x = 48 + 413 * i;
    text(board, label, x, 150, 20, ink, 2);
    return frame(board, label, x, 195, 398, 338, i === 2 ? '#E1EFF2' : '#74797B', 24);
  });
  dialog(panels[0], primary);
  dialog(panels[1], highContrast);
  write(panels[2], '문구 남기기', 111);
  write(panels[2], '독후감 쓰기', 185);
  const details = [
    ['모서리와 여백', '모달 22pt   /   버튼 10pt', '좌우와 하단 여백 12pt   /   버튼 간격 10pt'],
    ['주요 동작', '슬라이더와 확인 버튼은 같은 색을 사용해요.', '대비 증가를 켜면 두 요소가 함께 진해져요.'],
    ['아이콘과 글자', '흰색 배경에는 같은 청록색을 사용해요.', '버튼 높이 40pt   /   터치 영역 44pt']
  ];
  details.forEach(([title, first, second], i) => {
    const x = 48 + i * 413;
    text(board, title, x, 572, 18, ink, 2);
    text(board, first, x, 612, 15, sub);
    text(board, second, x, 639, 15, sub);
  });
  frame(board, '구분선', 48, 702, 1224, 1, 'border/subtle');
  [primary, highContrast, secondary, accent].forEach((key, i) => {
    frame(board, key, 48 + i * 310, 747, 32, 32, key, 10);
    text(board, key + '    ' + palette[key], 92 + i * 310, 752, 15, ink);
  });
}).catch(err => figma.closePlugin(String(err)));
