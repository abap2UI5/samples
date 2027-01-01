/*
 * Z2UI5_CL_SMP_APP_551 calls the editor Z2UI5_CL_SMP_APP_489 for two items,
 * each call with its own tag. Per call: the editor opens on the item it was
 * called for, and on the way back get_nav_tag( ) puts the result on that item
 * and on no other. Reset stays on the screen - check_nav_pending( ) says so.
 */
const fields = (page) => page.evaluate(() => [...document.querySelectorAll('input')].filter((e) => e.offsetParent !== null).map((e) => e.value));

const expectFields = async (page, what, test) => {
  const v = await fields(page);
  if (!test(v)) throw new Error(`expected: ${what} (fields: ${JSON.stringify(v)})`);
};

export default async (page, { press, expectText }) => {
  const edit = async (button, product, leave) => {
    await press(button);
    await expectText('Change the data and return', `"${button}" landed in Z2UI5_CL_SMP_APP_489`);
    const before = await fields(page);
    const input = page.locator('input:visible').first();
    await input.fill(product);
    await input.press('Tab');
    await press(leave);
    await expectText('Both Edit buttons call the same editor app', `back from "${button}" landed in 551`);
    return before;
  };

  let preset = await edit('Edit main item (tag MAIN)', 'Desk Lamp', 'confirm (event + r_data)');
  if (preset[0] !== 'Notebook Basic 15') throw new Error(`expected: the editor opens on the main item (fields: ${JSON.stringify(preset)})`);
  await expectFields(page, 'the confirmed product on the MAIN item only, tag MAIN',
    (v) => v[0] === 'Desk Lamp' && v[2] === 'Power Adapter' && v.includes('tag MAIN, event DATA_CONFIRMED'));
  await expectFields(page, 'check_nav_pending( ) true after nav_app_call( )', (v) => v.includes('EDIT_MAIN - the screen goes to the editor'));

  preset = await edit('Edit spare item (tag SPARE)', 'Not kept', 'cancel (event only)');
  if (preset[0] !== 'Power Adapter') throw new Error(`expected: the editor opens on the spare item (fields: ${JSON.stringify(preset)})`);
  await expectFields(page, 'a cancelled call changes no item, tag SPARE',
    (v) => v[0] === 'Desk Lamp' && v[2] === 'Power Adapter' && v.includes('tag SPARE, event DATA_CANCELLED'));

  await edit('Edit spare item (tag SPARE)', 'Mouse', 'confirm (event + r_data)');
  await expectFields(page, 'the confirmed product on the SPARE item only', (v) => v[0] === 'Desk Lamp' && v[2] === 'Mouse');

  await press('Reset');
  await expectFields(page, 'check_nav_pending( ) false on a round-trip that keeps the screen',
    (v) => v[0] === 'Notebook Basic 15' && v.includes('RESET - this app keeps the screen'));
};
