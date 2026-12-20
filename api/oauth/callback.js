export default async function handler(req, res) {
  const { code, error } = req.query;

  if (error || !code) {
    return res.send(errorPage(error || 'missing_code'));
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
      return res.send(errorPage(tokenError || 'no_token'));
    }

    return res.send(successPage(access_token));
  } catch (err) {
    return res.send(errorPage(err.message));
  }
}

function successPage(token) {
  const msg = JSON.stringify({ token, provider: 'github' });
  return `<!DOCTYPE html><html><body><script>
(function() {
  // Netlify CMS 2.x two-step OAuth handshake:
  // 1. Send "authorizing:github" to trigger CMS to register its listener
  // 2. When CMS responds, send the actual token
  function receiveMessage(e) {
    window.opener.postMessage(
      'authorization:github:success:${JSON.stringify(msg).slice(1, -1)}',
      e.origin
    );
  }
  window.addEventListener('message', receiveMessage, false);
  window.opener.postMessage('authorizing:github', '*');
})();
<\/script></body></html>`;
}

function errorPage(err) {
  return `<!DOCTYPE html><html><body><script>
(function() {
  function receiveMessage(e) {
    window.opener.postMessage(
      'authorization:github:error:' + JSON.stringify({ error: ${JSON.stringify(err)} }),
      e.origin
    );
  }
  window.addEventListener('message', receiveMessage, false);
  window.opener.postMessage('authorizing:github', '*');
})();
<\/script></body></html>`;
}
