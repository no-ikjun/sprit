const choiceColors = ['surface/remove', 'text/remove', 'surface/choice', 'text/choice'];
drawBoard('SPRIT  /  10 · 모달 버튼', ({ board, frame, text, ink, paper, sub, accent }) => {
  const cancel = ['취소', 'surface/control', 'text/body'];
  const panels = [
    ['작업 선택', '조국의 공부', '어떤 작업을 수행할까요?',
      ['도서 삭제', 'surface/remove', 'text/remove'], ['독서 시작', 'surface/choice', 'text/choice'],
      '도서 삭제를 누르면 확인 단계가 열려요.', '두 작업을 같은 크기와 굵기로 표시해요.'],
    ['일반 확인', '로그아웃', '이 기기에서 로그아웃할까요?',
      cancel, ['로그아웃', 'action/prominent', 'text/onFilled'],
      '저장, 수정, 독서 종료에도 같은 규칙을 적용해요.', '대비 증가를 켜면 확인 버튼이 진해져요.'],
    ['삭제 확인', '조국의 공부', '이 책을 내 서재에서 삭제할까요?',
      cancel, ['삭제', 'action/destructive', 'text/onFilled'],
      '삭제를 확정하는 버튼에 빨간 배경을 사용해요.', '문구 삭제와 기록 중지도 같은 방식으로 표시해요.'],
  ];
  function center(parent, label, y, size, color = ink) {
    const title = text(parent, label, 0, 0, size, color);
    title.x = (parent.width - title.width) / 2;
    title.y = y - title.height / 2;
  }
  text(board, 'SPRIT     /     iOS     10', 48, 38, 16, accent, 3);
  text(board, '모달 버튼', 48, 70, 34, ink, 3);
  panels.forEach(([name, title, message, left, right, first, second], i) => {
    const x = 48 + 413 * i;
    text(board, name, x, 154, 21, ink, 2);
    const panel = frame(board, name, x, 200, 398, 302, '#74797B', 24);
    const modal = frame(panel, title, 29, 60, 340, 182, paper, 22);
    center(modal, title, 48, 20);
    center(modal, message, 88, 16);
    [left, right].forEach(([label, fill, fg], index) => {
      const button = frame(modal, label, 12 + 163 * index, 120, 153, 50, fill, 10);
      center(button, label, 25, i === 1 && index === 1 ? 18 : 16, fg);
    });
    text(board, first, x, 529, 16, ink);
    text(board, second, x, 558, 15, sub);
  });
  frame(board, '구분선', 48, 619, 1224, 1, 'border/subtle');
  text(board, '작업 선택 색상', 48, 654, 18, ink, 2);
  choiceColors.forEach((key, i) => {
    const x = 48 + 310*i;
    frame(board, key, x, 710, 52, 52, key, 12);
    text(board, key, x+68, 708, 16, ink);
    text(board, palette[key], x+68, 735, 15, sub);
  });
}, choiceColors).catch(err => figma.closePlugin(String(err)));
