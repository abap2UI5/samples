/*
 * Z2UI5_CL_SMP_APP_554 calls itself level by level. The jump back to the
 * first level - nav_app_leave( client->get_app( id ) ) - only exists from the
 * second level on, so the generic steps never reach it: four levels down, one
 * press back to the first, which still holds its note; then the bare leave,
 * one level at a time.
 */
const fields = (page) => page.evaluate(() => [...document.querySelectorAll('input')].filter((e) => e.offsetParent !== null).map((e) => e.value));

const expectFields = async (page, what, test) => {
  const v = await fields(page);
  if (!test(v)) throw new Error(`expected: ${what} (fields: ${JSON.stringify(v)})`);
};

export default async (page, { press, expectText }) => {
  await expectText('Level 1');
  const note = page.locator('input:visible').first();
  await note.fill('first note');
  await note.press('Tab');

  await press('Deeper');
  await expectText('Level 2');
  await expectFields(page, 'level 2 reads the note of the first level with get_app( id )', (v) => v.includes('first note'));
  await press('Deeper');
  await expectText('Level 3');
  await press('Deeper');
  await expectText('Level 4');

  await press('Back to the first level');
  await expectText('Level 1', 'the jump landed on the first level');
  await expectFields(page, 'the first level as it was left, check_on_nav_back( ) true',
    (v) => v[0] === 'first note' && v.includes('back from level 4'));

  await press('Deeper');
  await expectText('Level 2');
  await press('Deeper');
  await expectText('Level 3');
  await page.locator('.sapMNavBack, [id$="navButton"]').first().click();
  await expectText('Level 2', 'the nav-back button returned one level');
  await expectFields(page, 'the bare nav_app_leave( ) goes to the caller', (v) => v.includes('back from level 3'));
};
