/*
 * Z2UI5_CL_SMP_APP_532 calls a popup-as-app (534) over its own page. Escape
 * closes that dialog in the browser alone, and as long as 534 does not hear
 * of it, it stays the current app and every button of the page behind it is
 * dead - which the generic steps cannot see: nothing fails, nothing happens.
 * So: close the popup app both ways, and the page still has to answer.
 */
const POPUP = 'Popup app - nav_app_call( ) of a dialog-only app: its return moves nothing';
const RERENDER = 'Re-render - view_display( ) without a transition: rebuilt in place';

export default async (page, { press, expectText, closePopups, waitForIdle }) => {
  await expectText('Rendered 1 time(s)');

  await press(POPUP);
  await expectText('This app shows a dialog and nothing else');
  await closePopups();
  await waitForIdle();
  await press(RERENDER);
  await expectText('Rendered 2 time(s)', 'the page answers after Escape closed the popup app');

  await press(POPUP);
  await expectText('This app shows a dialog and nothing else');
  await press('Close');
  await press(RERENDER);
  await expectText('Rendered 3 time(s)', 'the page answers after Close closed the popup app');

  await press('Deeper - nav_app_call( ) of page 1: no transition forward');
  await expectText('Page 1 arrived with');
  await press('Replace - nav_app_leave( ) to a new instance: a forward move');
  await expectText('Page 1 arrived with');
};
