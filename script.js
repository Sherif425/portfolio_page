/* Portfolio interactions — no dependencies. */
(function () {
  "use strict";

  document.documentElement.classList.add("js");

  /* ---------- Footer year ---------- */
  var yearEl = document.getElementById("year");
  if (yearEl) yearEl.textContent = new Date().getFullYear();

  /* ---------- Header shadow on scroll ---------- */
  var header = document.querySelector(".site-header");
  function onScroll() {
    if (header) header.classList.toggle("scrolled", window.scrollY > 10);
  }
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  /* ---------- Mobile navigation ---------- */
  var toggle = document.querySelector(".nav-toggle");
  var menu = document.getElementById("nav-menu");

  function closeMenu() {
    if (!toggle || !menu) return;
    toggle.setAttribute("aria-expanded", "false");
    menu.classList.remove("open");
  }

  if (toggle && menu) {
    toggle.addEventListener("click", function () {
      var open = toggle.getAttribute("aria-expanded") === "true";
      toggle.setAttribute("aria-expanded", String(!open));
      menu.classList.toggle("open", !open);
    });
    menu.addEventListener("click", function (e) {
      if (e.target.closest("a")) closeMenu();
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && menu.classList.contains("open")) {
        closeMenu();
        toggle.focus();
      }
    });
  }

  /* ---------- Active nav link ---------- */
  var navLinks = Array.prototype.slice.call(document.querySelectorAll('.nav-menu a[href^="#"]:not(.btn)'));
  var sections = navLinks
    .map(function (a) { return document.querySelector(a.getAttribute("href")); })
    .filter(Boolean);

  if ("IntersectionObserver" in window && sections.length) {
    var navObserver = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        navLinks.forEach(function (a) {
          var match = a.getAttribute("href") === "#" + entry.target.id;
          a.classList.toggle("active", match);
          if (match) a.setAttribute("aria-current", "true"); else a.removeAttribute("aria-current");
        });
      });
    }, { rootMargin: "-45% 0px -50% 0px" });
    sections.forEach(function (s) { navObserver.observe(s); });
  }

  /* ---------- Reveal on scroll ---------- */
  var revealEls = document.querySelectorAll(".reveal");
  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  if (!("IntersectionObserver" in window) || reduceMotion) {
    revealEls.forEach(function (el) { el.classList.add("visible"); });
  } else {
    var revealObserver = new IntersectionObserver(function (entries, obs) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) {
          entry.target.classList.add("visible");
          obs.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12, rootMargin: "0px 0px -40px 0px" });

    // Small stagger for siblings inside grids
    revealEls.forEach(function (el) {
      var siblings = el.parentElement ? el.parentElement.querySelectorAll(":scope > .reveal") : [];
      var index = Array.prototype.indexOf.call(siblings, el);
      if (index > 0) el.style.transitionDelay = Math.min(index * 70, 350) + "ms";
      revealObserver.observe(el);
    });
  }

  /* ---------- Placeholder links ---------- */
  document.querySelectorAll("a[data-placeholder]").forEach(function (a) {
    a.setAttribute("title", "Placeholder link — replace in index.html");
    a.addEventListener("click", function (e) {
      if (a.getAttribute("href") === "#") e.preventDefault();
    });
  });

  /* ---------- Contact form ---------- */
  var form = document.querySelector(".contact-form");
  if (!form) return;

  var statusEl = form.querySelector(".form-status");
  var submitBtn = form.querySelector('button[type="submit"]');
  var emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  // Change this to your own address — used only when no form backend is configured.
  var FALLBACK_EMAIL = "you@example.com";

  function setError(field, message) {
    var wrapper = field.closest(".field");
    var errorEl = document.getElementById(field.id + "-error");
    wrapper.classList.toggle("invalid", Boolean(message));
    field.setAttribute("aria-invalid", message ? "true" : "false");
    if (errorEl) errorEl.textContent = message || "";
  }

  function validate() {
    var valid = true;
    var name = form.elements.name;
    var email = form.elements.email;
    var details = form.elements.details;

    if (!name.value.trim()) { setError(name, "Please enter your name."); valid = false; }
    else setError(name, "");

    if (!email.value.trim()) { setError(email, "Please enter your email address."); valid = false; }
    else if (!emailPattern.test(email.value.trim())) { setError(email, "Please enter a valid email address."); valid = false; }
    else setError(email, "");

    if (details.value.trim().length < 20) { setError(details, "Please share a few details about your project (at least 20 characters)."); valid = false; }
    else setError(details, "");

    return valid;
  }

  ["name", "email", "details"].forEach(function (n) {
    form.elements[n].addEventListener("blur", function () {
      if (form.elements[n].getAttribute("aria-invalid") === "true") validate();
    });
  });

  function setStatus(msg, type) {
    statusEl.textContent = msg;
    statusEl.className = "form-status" + (type ? " " + type : "");
  }

  form.addEventListener("submit", function (e) {
    e.preventDefault();
    setStatus("", "");

    if (!validate()) {
      var firstInvalid = form.querySelector('[aria-invalid="true"]');
      if (firstInvalid) firstInvalid.focus();
      return;
    }

    // Honeypot: silently ignore bots
    if (form.elements._gotcha && form.elements._gotcha.value) return;

    var action = form.getAttribute("action") || "";

    // No backend configured yet → fall back to the visitor's email client
    if (!action || action.indexOf("YOUR_FORM_ID") !== -1) {
      var body =
        "Name: " + form.elements.name.value + "\n" +
        "Email: " + form.elements.email.value + "\n" +
        "Budget / Timeline: " + (form.elements.budget.value || "—") + "\n\n" +
        form.elements.details.value;
      window.location.href =
        "mailto:" + FALLBACK_EMAIL +
        "?subject=" + encodeURIComponent("Project inquiry from " + form.elements.name.value) +
        "&body=" + encodeURIComponent(body);
      setStatus("Opening your email app… If nothing happens, email " + FALLBACK_EMAIL + " directly.", "success");
      return;
    }

    submitBtn.disabled = true;
    submitBtn.textContent = "Sending…";

    fetch(action, {
      method: "POST",
      body: new FormData(form),
      headers: { Accept: "application/json" }
    })
      .then(function (res) {
        if (!res.ok) throw new Error("Request failed");
        form.reset();
        setStatus("Thanks! Your message was sent — I'll get back to you soon.", "success");
      })
      .catch(function () {
        setStatus("Sorry, something went wrong. Please email me directly at " + FALLBACK_EMAIL + ".", "error");
      })
      .then(function () {
        submitBtn.disabled = false;
        submitBtn.textContent = "Send Message";
      });
  });
})();
