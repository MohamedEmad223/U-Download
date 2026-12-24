// Points the download buttons at the newest APK. If anything fails, they keep
// their normal link to the latest release page.
(async () => {
  try {
    const response = await fetch(
      'https://api.github.com/repos/MohamedEmad223/U-Download/releases/latest',
      { headers: { Accept: 'application/vnd.github+json' } },
    );
    if (!response.ok) return;
    const release = await response.json();
    const apk = release.assets.find(
      (a) => a.name.includes('arm64-v8a') && a.name.endsWith('.apk'),
    );
    if (!apk) return;

    for (const link of document.querySelectorAll('[data-download]')) {
      link.href = apk.browser_download_url;
    }
    const version = release.tag_name.replace(/^v/i, '');
    const size = Math.round(apk.size / 1e6);
    document.querySelector('[data-release]').textContent =
      `Version ${version}, ${size} MB`;
  } catch {
    // Offline or rate limited: the fallback link still works.
  }
})();
