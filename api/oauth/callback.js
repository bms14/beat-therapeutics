export default async function handler(req, res) {
  const { code, error } = req.query;

  function page(status, detail) {
    const msg = status === 'success'
      ? `authorization:github:success:${JSON.stringify({ token: detail, provider: 'github' })}`
      : `authorization:github:error:${JSON.stringify({ error: detail })}`;

    return `<!DOCTYPE html><html><body style="font-family:monospace;padding:20px">
<p><b>Status:</b> ${status}</p>
<p><b>Detail:</b> ${status === 'success' ? detail.slice(0,8) + '...' : detail}</p>
<p><b>window.opener:</b> <span id="op">checking...</span></p>
<p id="result"></p>
<script>
var msg = ${JSON.stringify(msg)};
var openerEl = document.getElementById('op');
var resultEl = document.getElementById('result');
if (window.opener) {
  openerEl.textContent = 'found';
  try {
    window.opener.postMessage(msg, '*');
    resultEl.textContent = 'postMessage sent OK — closing in 3s';
  } catch(e) {
    resultEl.textContent = 'postMessage error: ' + e.message;
  }
  setTimeout(function() { window.close(); }, 3000);
} else {
  openerEl.textContent = 'NULL — cannot communicate with parent';
  resultEl.textContent = 'Trying localStorage fallback...';
  try {
    localStorage.setItem('decap-oauth-token', msg);
    resultEl.textContent += ' stored. Close this window and refresh /admin';
  } catch(e) {
    resultEl.textContent += ' failed: ' + e.message;
  }
}
</script>
</body></html>`;
  }

  if (error || !code) {
    return res.send(page('error', error || 'missing_code'));
  }

  try {
    const tokenRes = await fetch('https://github.com/login/oauth/access_token', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
      body: JSON.stringify({
        client_id: process.env.OAUTH_CLIENT_ID,
        client_secret: process.env.OAUTH_CLIENT_SECRET,
        code,
      }),
    });

    const data = await tokenRes.json();
    const { access_token, error: tokenError } = data;

    if (tokenError || !access_token) {
      return res.send(page('error', tokenError || `no_token — raw: ${JSON.stringify(data)}`));
    }

    return res.send(page('success', access_token));
  } catch (err) {
    return res.send(page('error', err.message));
  }
}
