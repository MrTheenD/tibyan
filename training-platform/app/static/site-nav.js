(function () {
  const bar = document.querySelector('.x-site-bar');
  if (bar) {
    function updateBar() {
      bar.classList.toggle('is-scrolled', window.scrollY > 2);
    }
    window.addEventListener('scroll', updateBar, { passive: true });
    window.addEventListener('pageshow', updateBar);
    updateBar();
  }

  // Back to top: shown once the reader is well down the page, its ring full at
  // the end. The page's height changes (images, the reader), so it is measured
  // each time.
  const top = document.querySelector('[data-totop]');
  if (top) {
    const ring = top.querySelector('[data-totop-fill]');
    let queued = false;
    function updateTop() {
      queued = false;
      const room = document.documentElement.scrollHeight - window.innerHeight;
      const read = room > 0 ? Math.min(1, Math.max(0, window.scrollY / room)) : 0;
      ring.style.strokeDashoffset = 100 - read * 100;
      top.hidden = window.scrollY < Math.min(400, window.innerHeight / 2);
    }
    function queueTop() {
      if (queued) return;
      queued = true;
      requestAnimationFrame(updateTop);
    }
    window.addEventListener('scroll', queueTop, { passive: true });
    window.addEventListener('resize', queueTop);
    window.addEventListener('pageshow', queueTop);
    if ('ResizeObserver' in window) new ResizeObserver(queueTop).observe(document.body);
    top.addEventListener('click', function () {
      const calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      window.scrollTo({ top: 0, behavior: calm ? 'auto' : 'smooth' });
      // The button goes away at the top: the keyboard goes on from the logo.
      const logo = document.querySelector('.x-logo');
      if (logo) logo.focus({ preventScroll: true });
    });
    updateTop();
  }

  const button = document.querySelector('.x-menu-toggle');
  const drawer = document.getElementById('site-drawer');
  if (!button || !drawer || typeof drawer.showModal !== 'function') return;

  const narrow = window.matchMedia('(max-width: 760px)');
  button.closest('.x-top').classList.add('x-top-has-drawer');
  button.hidden = false;

  button.addEventListener('click', function () {
    drawer.showModal();
    button.setAttribute('aria-expanded', 'true');
  });
  drawer.querySelector('.x-menu-close').addEventListener('click', function () {
    drawer.close();
  });
  drawer.addEventListener('close', function () {
    button.setAttribute('aria-expanded', 'false');
  });
  drawer.addEventListener('click', function (event) {
    if (event.target.closest('a')) {
      drawer.close();
      return;
    }
    if (event.target !== drawer) return;
    const bounds = drawer.getBoundingClientRect();
    if (event.clientX < bounds.left || event.clientX > bounds.right ||
        event.clientY < bounds.top || event.clientY > bounds.bottom) {
      drawer.close();
    }
  });
  narrow.addEventListener('change', function (event) {
    if (!event.matches && drawer.open) drawer.close();
  });
})();
