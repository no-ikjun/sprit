drawBoard('SPRIT  /  09 · 입력창과 목록', ({ board, frame, text, paint, ink, paper, sub, accent, light }) => {
  const bg = 'surface/canvas', stroke = 'border/subtle';
  function center(p, s, y, color = ink, size = 16) {
    const label = text(p, s, 0, 0, size, color);
    label.x = (p.width - label.width) / 2;
    label.y = y - label.height / 2;
  }
  function input(p, label, y, active, number = false) {
    const box = frame(p, label, number ? 138 : 20, y, number ? 168 : 352, 48, bg, number ? 10 : 12);
    box.strokes = [paint(active ? 'action/primary' : stroke)];
    box.strokeWeight = active ? 2 : 1;
    if (number) {
      center(box, label, 24, active ? ink : 'text/placeholder');
      text(p, '쪽', 316, y + 13, 15, sub);
    } else text(box, label, 14, 12, 16, 'text/placeholder', 0);
  }
  text(board, 'SPRIT     /     iOS     09', 48, 38, 16, accent, 3);
  text(board, '입력창과 목록', 48, 70, 34, ink, 3);
  const [form, list, states] = ['입력과 포커스', '서재 순서 변경', '기록과 소셜'].map((title,i) => {
    const x = 48 + i * 416;
    text(board, title, x, 150, 21, ink, 2);
    return frame(board, title, x, 198, 392, 508, paper, 20);
  });
  text(form, '비밀번호 변경', 20, 22, 18, ink, 2);
  input(form, '새 비밀번호', 62, false);
  input(form, '비밀번호 확인', 122, false);
  text(form, '목표 독서량', 42, 216, 15);
  text(form, '시작 페이지', 42, 272, 15);
  input(form, '20', 204, true, true);
  input(form, '예) 11', 260, false, true);
  text(form, '문구 남기기', 20, 343, 18, ink, 2);
  const note = frame(form, '문구 입력', 20, 383, 352, 102, bg, 12);
  note.strokes = [paint(stroke)];
  text(note, '기억하고 싶은 문장을 적어보세요.', 14, 12, 16, 'text/placeholder', 0);
  center(list, '서재 순서 변경', 40, ink, 17);
  text(list, '취소', 24, 27, 16);
  text(list, '완료', 336, 27, 16);
  text(list, '손잡이를 끌어 순서를 바꿔보세요.', 24, 88, 14, sub);
  ['책갈피','나의 책 정보','저장된 문구 (스크랩)','독후감'].forEach((title,i) => {
    const row = frame(list, title, 0, 130+i*60, 392, 60, paper);
    text(row, title, 24, 18, 16, ink, 0);
    for (let j=0;j<3;j++) frame(row, '손잡이', 348, 24+5*j, 20, 1.5, sub, 0.75);
    if (i===1) row.effects = [{type:'DROP_SHADOW',color:{r:0,g:0,b:0,a:0.1},offset:{x:0,y:2},radius:8,visible:true,blendMode:'NORMAL'}];
    else frame(row, '구분선', 24, 59, 344, 1, stroke);
  });
  list.appendChild(list.children.find(n=>n.name==='나의 책 정보'));
  center(list, '독후감이 아직 없어요 📑', 437, sub);
  text(states, '요즘 인기있는 책이에요 📖', 20, 22, 18, ink, 2);
  const card = frame(states, '도서 정보', 20, 62, 352, 146, bg, 12);
  const book = figma.createNodeFromSvg(assets.book_icon);
  card.appendChild(book); book.rescale(64/book.width); book.x=21; book.y=(146-book.height)/2;
  text(card, 'Go Go 카카오프렌즈 26\n폴란드', 105, 18, 16, ink, 2);
  text(card, '김미영 · 아울북', 105, 86, 14, sub);
  text(states, '리뷰', 20, 232, 18, ink, 2);
  text(states, '아직 등록된 리뷰가 없어요.', 20, 269, 15, sub);
  text(states, '오늘의 기록', 20, 326, 18, ink, 2);
  [...'일월화수목금토'].forEach((day,i)=>{
    const slot=frame(states, day, 32+50*i, 369, 28, 24, i===1 ? light : null, 12);
    center(slot,day,12,i===1 ? accent : sub,13);
  });
  const search = frame(states, '지도 검색', 110, 435, 172, 44, bg, 14);
  text(search, '현재 위치에서 검색', 17, 11, 15, accent);
  const icon = figma.createNodeFromSvg(assets.location_define_icon);
  search.appendChild(icon); icon.x=140; icon.y=13;
  for(const path of icon.findAll(n=>n.type==='VECTOR')) path.fills=[paint(accent)];
  ['한 줄과 여러 줄 입력은 12pt, 숫자 입력은 10pt', '이동하는 행은 흰 배경과 옅은 그림자 유지', '위치 확인이 늦어지면 기본 지도로 전환'].forEach((s,i)=>text(board,s,48+416*i,738,15,sub));
}).catch(err => figma.closePlugin(String(err)));
