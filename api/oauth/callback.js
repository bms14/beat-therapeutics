export default async function handler(req, res) {
  const { code, error } = req.query;
  const proto = req.headers['x-forwarded-proto'] || 'https';
  const host = req.headers['x-forwarded-host'] || req.headers.host;
  const origin = `${proto}://${host}`;

  function respond(message) {
    return res.send(`<!DOCTYPE html><html><body><script>
(function() {
  var msg = ${JSON.stringify(message)};
  if (window.opener) {
    window.opener.postMessage(msg, ${JSON.stringify(origin)});
    setTimeout(function() { window.close(); }, 200);
  } else {
    document.body.innerText = 'Auth complete — pode fechar esta janela.';
  }
})();
</script></body></html>`);
  }

  if (error || !code) {
    return respond('authorization:github:error:' + JSON.stringify({ error: error || 'missing_code' }));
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
      return respond('authorization:github:error:' + JSON.stringify({ error: tokenError || 'no_token', raw: data }));
    }

    return respond('authorization:github:success:' + JSON.stringify({ token: access_token, provider: 'github' }));
  } catch (err) {
    return respond('authorization:github:error:' + JSON.stringify({ error: err.message }));
  }
}
