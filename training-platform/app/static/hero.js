// The opening video: plays while it is on screen, unless the visitor asked
// for less motion or for less data; the button stops and starts it.
(function () {
  var box = document.querySelector('[data-hero]');
  if (!box) return;
  var video = box.querySelector('video');
  var button = box.querySelector('[data-hero-toggle]');
  // Only WebKit shows HEVC's alpha, and it is the one that has GestureEvent;
  // the others may decode HEVC but on black.
  video.src = video.dataset.src + ('GestureEvent' in window ? '.mp4' : '.webm') + '?v=' + video.dataset.v;
  var calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches ||
    !!(navigator.connection && navigator.connection.saveData);
  var stopped = calm;
  function show() {
    var on = !video.paused;
    button.querySelector('[data-icon-play]').toggleAttribute('hidden', on);
    button.querySelector('[data-icon-pause]').toggleAttribute('hidden', !on);
    button.setAttribute('aria-label', on ? button.dataset.pauseText : button.dataset.playText);
  }
  button.hidden = false;
  show();
  button.addEventListener('click', function () {
    stopped = !video.paused;
    if (stopped) video.pause(); else video.play().catch(function () {});
  });
  video.addEventListener('play', show);
  video.addEventListener('pause', show);
  if (!('IntersectionObserver' in window)) return;
  new IntersectionObserver(function (entries) {
    if (!entries[0].isIntersecting) video.pause();
    else if (!stopped) video.play().catch(function () {});
  }, { threshold: 0.25 }).observe(box);
})();
