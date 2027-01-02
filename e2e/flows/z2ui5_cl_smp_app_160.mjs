/*
 * Z2UI5_CL_SMP_APP_160: every column sorts by the field it shows. The model
 * carries the ABAP component names in upper case, so a sortProperty written
 * in lower case names nothing and the order that comes out has nothing to do
 * with the column.
 */
export default async (page, { waitForIdle }) => {
  const first = await page.evaluate(() => {
    const El = sap.ui.require('sap/ui/core/Element');
    const table = Object.values(El.registry.all()).find((c) => c.getMetadata().getName() === 'sap.ui.table.Table');
    const row = () => table.getContextByIndex(0).getObject();
    return table.getColumns().filter((c) => /PL_TOTAL|PER_CENT_TOTAL/i.test(c.getSortProperty()))
      .map((c) => [c.getSortProperty(), ...['Ascending', 'Descending'].map((order) => { table.sort(c, order); return row().INDEX; })]);
  });
  await waitForIdle();
  if (first.length !== 2) throw new Error(`expected: two numeric columns (got ${JSON.stringify(first)})`);
  for (const [name, asc, desc] of first) {
    if (asc !== 1 || desc !== 10) throw new Error(`expected: by ${name}, row 1 first ascending and row 10 first descending (got ${asc} and ${desc})`);
  }
};
