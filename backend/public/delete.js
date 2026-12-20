const form = document.querySelector('form');
const button = form.querySelector('button');
const statusLine = form.querySelector('[role=status]');
form.addEventListener('submit', async event => {
  event.preventDefault();
  if (button.disabled || !form.reportValidity()) return;
  button.disabled = true;
  const key = form.querySelector('#key').value;
  form.reset();
  statusLine.textContent = 'Checking account…';
  try {
    const send = (method, headers = {}) => fetch('/account', {
      method, headers: {Authorization: 'Bearer ' + key, ...headers},
      credentials: 'omit', redirect: 'error', signal: AbortSignal.timeout(12000),
    });
    const check = await send('POST', {'X-Activity': 'verify'});
    if (check.status === 404) {
      statusLine.textContent = 'No registration found. Check your key or a previous deletion.';
      return;
    }
    if (check.status !== 204 || (await send('DELETE')).status !== 204) throw Error();
    statusLine.textContent = 'Your device account has been deleted.';
  } catch {
    statusLine.textContent = 'Unable to confirm deletion. Check your connection and retry in a minute.';
  } finally {
    button.disabled = false;
  }
});
button.disabled = false;
