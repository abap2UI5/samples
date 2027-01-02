/*
 * Z2UI5_CL_SMP_APP_012 and its sub-app Z2UI5_CL_SMP_APP_020: Escape closes a
 * Dialog in the browser alone. Without afterClose the backend never heard of
 * it - the view destroyed behind the dialog stayed away, and the sub-app
 * stayed the running app under a page whose buttons it does not answer. The
 * buttons come first: closing from the backend must not fire afterClose too.
 */
const NO_BACKGROUND = 'popup rendering, no background rendering';
const SUB_NO_BACKGROUND = 'popup rendering, no background';
const SUB_KEEP_VIEW = 'popup rendering, hold previous view';

export default async (page, { press, expectText, waitForIdle }) => {
  for (const [open, answer] of [[NO_BACKGROUND, 'continue pressed'], [SUB_KEEP_VIEW, 'POPUP_DECIDE_CONTINUE pressed']]) {
    await press(open);
    await press('Continue');
    await expectText(answer, `"${open}": Continue was answered`);
    await page.waitForTimeout(600);
    await waitForIdle();
    if (await page.getByText('cancel pressed').count()) throw new Error(`"${open}": Continue was followed by a cancel`);
  }
  for (const open of [NO_BACKGROUND, SUB_NO_BACKGROUND, SUB_KEEP_VIEW]) {
    await press(open);
    await page.keyboard.press('Escape');
    await page.waitForTimeout(600);
    await waitForIdle();
    await expectText('Popup in same App', `"${open}", then Escape: the page is on the screen`);
    await press('popup, background unchanged (default) - close with server');
    await expectText('you have to make a decision now', `"${open}", then Escape: the page answers its buttons`);
    await press('Continue');
  }
};
