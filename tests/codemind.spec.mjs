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
  await expect(page.locator('#editor .cm-content')).toContainText('# Proyecto de prueba iOS');
});

test('recibir una propuesta de IA, mostrarla y aplicarla al editor', async ({ page }) => {
  await page.evaluate(() => {
    const code = document.querySelector('#editor .cm-content').innerText;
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
