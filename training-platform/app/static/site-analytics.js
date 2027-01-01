(() => {
  const button = document.querySelector("[data-site-analytics]");
  const canonical = document.querySelector('link[rel="canonical"]');
  if (!button || !canonical || !/^G-[A-Z0-9]+$/.test(button.dataset.siteAnalytics)) return;
  const id = button.dataset.siteAnalytics;
  const preference = "tibyan-site-analytics-v1";
  const platforms = new Set(["google-play", "app-store", "mac-app-store", "microsoft-store", "appgallery"]);
  const placements = new Set(["home_primary", "home_stores", "download_stores"]);
  const campaigns = {
    facebook: "memorization",
    instagram: "mushaf",
    youtube: "download",
  };
  let allowed = false;
  try {
    allowed = localStorage.getItem(preference) === "yes";
  } catch {
    return;
  }

  function start() {
    window.dataLayer = window.dataLayer || [];
    function gtag() { window.dataLayer.push(arguments); }
    const location = new URL(canonical.href);
    const query = new URLSearchParams(window.location.search);
    const source = query.get("utm_source");
    if (Object.hasOwn(campaigns, source) && query.get("utm_medium") === "organic_social" &&
        query.get("utm_campaign") === "tibyan_search_30d" && query.get("utm_content") === campaigns[source]) {
      for (const key of ["utm_source", "utm_medium", "utm_campaign", "utm_content"]) {
        location.searchParams.set(key, query.get(key));
      }
    }
    const referrer = document.referrer ? new URL(document.referrer).origin : "";
    gtag("js", new Date());
    gtag("config", id, {
      allow_google_signals: false,
      allow_ad_personalization_signals: false,
      page_location: location.href,
      page_referrer: referrer,
    });
    function storeClick(event) {
      // Middle-button uses auxclick. Primary clicks, including keyboard
      // activation and Ctrl/Cmd-click, use click.
      if (event.type === "auxclick" && event.button !== 1) return;
      const link = event.target.closest?.("a[data-store-platform]");
      if (!allowed || !link) return;
      const { storePlatform: platform, storePlacement: placement } = link.dataset;
      if (platforms.has(platform) && placements.has(placement)) {
        gtag("event", "store_click", { send_to: id, platform, placement });
      }
    }
    document.addEventListener("click", storeClick);
    document.addEventListener("auxclick", storeClick);
    const script = document.createElement("script");
    script.async = true;
    script.src = "https://www.googletagmanager.com/gtag/js?id=" + id;
    document.head.append(script);
  }

  button.textContent = allowed ? button.dataset.disable : button.dataset.enable;
  button.hidden = false;
  button.addEventListener("click", () => {
    try {
      localStorage.setItem(preference, allowed ? "no" : "yes");
    } catch {
      return;
    }
    if (allowed) window["ga-disable-" + id] = true;
    allowed = !allowed;
    window.location.reload();
  });
  window.addEventListener("pageshow", (event) => {
    if (event.persisted && (localStorage.getItem(preference) === "yes") !== allowed) {
      window["ga-disable-" + id] = true;
      window.location.reload();
    }
  });
  if (allowed) start();
})();
