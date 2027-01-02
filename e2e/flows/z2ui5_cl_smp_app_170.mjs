/*
 * Z2UI5_CL_SMP_APP_170: the tab picked in the dialog is kept, so the dialog
 * opened again shows that tab - and the page that belongs to it.
 */
const currentPage = (page) => page.evaluate(() => {
  const El = sap.ui.require('sap/ui/core/Element');
  const nav = Object.values(El.registry.all()).find((c) => c.getMetadata().getName() === 'sap.m.NavContainer' && /NavCon$/.test(c.getId()));
  return nav?.getCurrentPage()?.getTitle();
});

export default async (page, { press, pressItem }) => {
  const expectPage = async (title, when) => {
    const got = await currentPage(page);
    if (got !== title) throw new Error(`expected: "${title}" ${when} (got "${got}")`);
  };
  await press('Open Popup...');
  await expectPage('first page', 'when the dialog opens');
  await pressItem('Applications');
  await expectPage('second page', 'after picking Applications');
  await press('OK');
  await press('Open Popup...');
  await expectPage('second page', 'under the kept tab Applications when the dialog opens again');
};
