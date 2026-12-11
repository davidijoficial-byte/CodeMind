import { test, expect } from '@playwright/test';

test.beforeEach(async ({ page }) => {
  await page.addInitScript(() => {
    if (!sessionStorage.getItem('__codemind_test_reset')) {
      localStorage.removeItem('codemind-projects-v1');
      localStorage.removeItem('codemind-code');
      sessionStorage.setItem('__codemind_test_reset', '1');
    }
  });
  await page.goto('http://127.0.0.1:4173/');
  await page.locator('#editor .cm-editor').waitFor();
});

test('crear un proyecto y conservarlo al recargar', async ({ page }) => {
  await page.locator('#newProject').click();
  await expect(page.locator('#projectNameDialog')).toHaveClass(/visible/);
  await page.locator('#projectNameValue').fill('Proyecto de prueba iOS');
  await page.locator('#projectNameAccept').click();

  await expect(page.locator('#projectSelect')).toHaveValue('Proyecto de prueba iOS');
  await expect(page.locator('#editor .cm-content')).toContainText('# Proyecto de prueba iOS');

  await page.reload();
  await page.locator('#editor .cm-editor').waitFor();
  await expect(page.locator('#projectSelect')).toHaveValue('Proyecto de prueba iOS');
});

test('crear un archivo Python nuevo', async ({ page }) => {
  await page.locator('#newFile').click();
  await expect(page.locator('#projectNameDialog')).toHaveClass(/visible/);
  await page.locator('#projectNameValue').fill('funciones.py');
  await page.locator('#projectNameAccept').click();
  await expect(page.locator('#fileSelect')).toHaveValue('funciones.py');
  await expect(page.locator('#editor .cm-content')).toContainText('# funciones.py');
});

test('importar un archivo Python desde el selector web', async ({ page }) => {
  await page.locator('#openFile').setInputFiles({
    name: 'importado_prueba.py',
    mimeType: 'text/x-python',
    buffer: Buffer.from('print("IMPORTADO_OK")\n')
  });
  await expect(page.locator('#fileSelect')).toHaveValue('importado_prueba.py');
  await expect(page.locator('#editor .cm-content')).toContainText('IMPORTADO_OK');
});

test('los botones nativos envían acciones de importar y exportar', async ({ page }) => {
  await page.evaluate(() => {
    window.__CODEMIND_IOS__ = true;
    window.webkit = { messageHandlers: { codeMindFiles: {
      postMessage(payload) { window.__lastFileAction = payload; }
    } } };
  });

  await page.locator('#importFile').click();
  await expect.poll(() => page.evaluate(() => window.__lastFileAction?.action)).toBe('import');

  await page.locator('#editor .cm-content').click();
  await page.locator('#save').click();
  await expect.poll(() => page.evaluate(() => window.__lastFileAction?.action)).toBe('export');
  expect(await page.evaluate(() => window.__lastFileAction.filename)).toBe('main.py');
  expect(await page.evaluate(() => typeof window.__lastFileAction.content)).toBe('string');
});

test('la devolución nativa de un archivo lo añade al proyecto', async ({ page }) => {
  await page.evaluate(() => window.CodeMindNativeFileImported({
    name: 'desde_iphone.py',
    content: 'print("IMPORTADO_NATIVO_OK")'
  }));
  await expect(page.locator('#fileSelect')).toHaveValue('desde_iphone.py');
  await expect(page.locator('#editor .cm-content')).toContainText('IMPORTADO_NATIVO_OK');
});

test('recibir una propuesta de IA y aplicarla al editor', async ({ page }) => {
  await page.evaluate(() => {
    const code = '# Bienvenido a CodeMind 💜\n# Escribe Python y pulsa Ejecutar.\n\ndef saludar(nombre):\n    mensaje = f"Hola, {nombre}!"\n    print(mensaje)\n\nsaludar("CodeMind")\n';
    window.__codeMindPending = {
      code,
      from: 0,
      to: code.length,
      answer: document.createElement('div')
    };
    window.receiveNativeAIResponse({
      ok: true,
      reply: 'He preparado el cambio.\n[[CODEMIND_PROPOSAL_START]]\n```python\nprint("APLICADO_OK")\n```\n[[CODEMIND_PROPOSAL_END]]'
    });
  });

  await expect(page.locator('#aiProposal')).toHaveClass(/visible/);
  await expect(page.locator('#aiProposalCode')).toContainText('APLICADO_OK');
  await page.locator('#applyAIProposal').click();
  await expect(page.locator('#editor .cm-content')).toContainText('APLICADO_OK');
  await expect(page.locator('#aiProposal')).not.toHaveClass(/visible/);
});

test('crear proyectos en pantalla de iPhone, cambiar entre ellos y conservarlos', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.evaluate(() => { window.__CODEMIND_IOS__ = true; });

  await page.locator('#newProject').click();
  await page.locator('#projectNameValue').fill('Proyecto iPhone A');
  await page.locator('#projectNameAccept').click();
  await expect(page.locator('#projectSelect')).toHaveValue('Proyecto iPhone A');

  await page.locator('#newFile').click();
  await page.locator('#projectNameValue').fill('pantalla.py');
  await page.locator('#projectNameAccept').click();
  await expect(page.locator('#fileSelect')).toHaveValue('pantalla.py');

  await page.locator('#newProject').click();
  await page.locator('#projectNameValue').fill('Proyecto iPhone B');
  await page.locator('#projectNameAccept').click();
  await expect(page.locator('#projectSelect')).toHaveValue('Proyecto iPhone B');

  await page.locator('#projectSelect').selectOption('Proyecto iPhone A');
  await expect(page.locator('#fileSelect')).toHaveValue('main.py');
  await page.locator('#fileSelect').selectOption('pantalla.py');
  await expect(page.locator('#editor .cm-content')).toContainText('# pantalla.py');

  await page.reload();
  await page.locator('#editor .cm-editor').waitFor();
  await expect(page.locator('#projectSelect')).toHaveValue('Proyecto iPhone A');
  await expect(page.locator('#fileSelect')).toHaveValue('pantalla.py');
});
