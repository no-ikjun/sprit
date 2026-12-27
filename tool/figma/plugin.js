// Local design plugin. Reads only this collection when exporting.
const collectionName = 'SPRIT · iOS 27';
async function run() {
  const groups = (await figma.variables.getLocalVariableCollectionsAsync()).filter(
    (c) => c.name === collectionName
  );
  if (groups.length > 1) throw Error('같은 이름의 컬렉션이 두 개 이상입니다.');
  let group = groups[0];
  const keys = Object.keys(palette);
  if (!group) {
    if (
      typeof drawBoard !== 'function' ||
      figma.currentPage.name !== 'UI Design' ||
      !figma.currentPage.children.some((n) => n.name === 'SPRIT 1.1 업데이트')
    ) {
      throw Error('SPRIT 파일의 UI Design 페이지와 컬렉션을 확인하세요.');
    }
    const created = [];
    try {
      group = figma.variables.createVariableCollection(collectionName);
      created.push(group);
      group.renameMode(group.defaultModeId, 'Light');
      const colors = {};
      for (const key of keys) {
        const v = figma.variables.createVariable(key, group, 'COLOR');
        v.setValueForMode(group.defaultModeId, figma.util.rgb(palette[key]));
        const property = key.replace(/\/(.)/g, (_, letter) => letter.toUpperCase());
        v.description = 'Flutter · ColorSet.' + property;
        colors[key] = v;
      }
      await drawBoard(colors, created);
    } catch (error) {
      for (const node of created.reverse()) {
        try {
          node.remove();
        } catch (ignored) {}
      }
      throw error;
    }
  }
  const light = group.modes.find((mode) => mode.name === 'Light');
  if (!light) throw Error('Light 모드를 확인하세요.');
  const exported = {};
  for (const id of group.variableIds) {
    const v = await figma.variables.getVariableByIdAsync(id);
    if (!v || !keys.includes(v.name)) continue;
    if (v.name in exported) throw Error(v.name + ' 변수가 중복되었습니다.');
    const color = v.valuesByMode[light.modeId];
    if (!color || v.resolvedType !== 'COLOR' || color.type || color.a !== 1)
      throw Error(v.name + ' 단색 값을 확인하세요.');
    exported[v.name] =
      '#' +
      [color.r, color.g, color.b]
        .map((n) => ('0' + Math.round(n * 255).toString(16)).slice(-2))
        .join('')
        .toUpperCase();
  }
  if (Object.keys(exported).length !== keys.length) throw Error('누락된 색상 변수가 있습니다.');
  const json = JSON.stringify(exported, null, 2);
  figma.showUI(
    `
    <style>
      body { font: 13px system-ui; margin: 18px; color: #22343a }
      textarea {
        box-sizing: border-box; width: 100%; height: 335px; padding: 12px;
        border: 1px solid #dde6ea; border-radius: 9px; background: #f2f8fa;
        font: 12px/16px monospace; resize: none
      }
      button {
        padding: 10px 20px; border: 0; background: #83d1d6; color: #063a42;
        font-weight: 600; border-radius: 8px; float: right
      }
      p { line-height: 36px }
    </style>
    <h3>SPRIT · iOS 27　/　Light</h3>
    <textarea readonly onclick="this.select()">${json}</textarea>
    <p>${keys.length}개 색상 변수<button id="save">JSON 내보내기</button></p>
    <script>
      document.getElementById('save').onclick = () => {
        const link = document.createElement('a');
        const content = document.querySelector('textarea').value;
        link.href = URL.createObjectURL(new Blob([content], { type: 'application/json' }));
        link.download = 'sprit-colors.json';
        link.click();
      };
    </script>`,
    { title: 'SPRIT · iOS Colors', width: 392, height: 484 }
  );
}
run().catch((error) => figma.closePlugin('SPRIT · ' + error.message));
