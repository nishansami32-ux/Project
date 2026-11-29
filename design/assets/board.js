/* Stock Monitor design board — interaction layer */
(function () {
  const board = document.querySelector('.board');
  const slider = document.getElementById('zoom');
  const label = document.getElementById('zoomVal');
  const themeBtn = document.getElementById('themeBtn');
  const root = document.documentElement;

  let manual = false;

  function applyZoom(percent) {
    const value = Math.min(100, Math.max(35, Math.round(percent)));
    board.style.setProperty('--zoom', String(value / 100));
    slider.value = String(value);
    label.textContent = value + '%';
  }

  function fit() {
    const available = window.innerWidth - 28;
    applyZoom(Math.min(100, (available / 1600) * 100));
  }

  slider.addEventListener('input', () => {
    manual = true;
    applyZoom(Number(slider.value));
  });

  window.addEventListener('resize', () => {
    if (!manual) fit();
  });

  /* theme */
  const saved = localStorage.getItem('sm-theme');
  if (saved === 'light') root.setAttribute('data-theme', 'light');

  function paintThemeIcon() {
    const icon = root.getAttribute('data-theme') === 'light' ? 'moon' : 'sun';
    themeBtn.innerHTML = '<i data-lucide="' + icon + '"></i>';
    if (window.lucide) window.lucide.createIcons();
  }

  themeBtn.addEventListener('click', () => {
    const next = root.getAttribute('data-theme') === 'light' ? 'dark' : 'light';
    root.setAttribute('data-theme', next);
    localStorage.setItem('sm-theme', next);
    paintThemeIcon();
  });

  /* keyboard: d = dark/light, 0 = fit, 1 = 100% */
  document.addEventListener('keydown', (event) => {
    const tag = (event.target.tagName || '').toLowerCase();
    if (tag === 'input' || tag === 'textarea' || event.metaKey || event.ctrlKey) return;
    if (event.key === 'd') themeBtn.click();
    if (event.key === '0') { manual = false; fit(); }
    if (event.key === '1') { manual = true; applyZoom(100); }
  });

  /* boot */
  fit();
  paintThemeIcon();

  if (window.lucide) window.lucide.createIcons();
  else window.addEventListener('load', () => window.lucide && window.lucide.createIcons());
})();
