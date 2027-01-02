/*
 * Z2UI5_CL_SMP_APP_279: text typed and NOT submitted is unsaved as well, so
 * leaving asks. Started on its own the page has no app to go back to and
 * hides the back button - its event is fired on the Page instead.
 */
const back = (page) => page.evaluate(() => {
  const El = sap.ui.require('sap/ui/core/Element');
  Object.values(El.registry.all()).find((c) => c.getMetadata().getName() === 'sap.m.Page').fireNavButtonPress();
});

export default async (page, { press, expectText, waitForIdle }) => {
  const input = page.locator('input:visible').first();
  await input.fill('not submitted');
  await input.press('Tab');
  await back(page);
  await page.waitForTimeout(250);
  await waitForIdle();
  await expectText('Your entries will be lost', 'leaving with typed text asks first');
  await press('Cancel');
  if ((await input.inputValue()) !== 'not submitted') throw new Error('expected: Cancel keeps the typed text');
};
