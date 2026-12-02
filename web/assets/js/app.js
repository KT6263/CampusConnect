(function () {
  const THEME_KEY = "campusconnect_theme";
  const body = document.body;
  const savedTheme = localStorage.getItem(THEME_KEY);

  if (savedTheme === "light") {
    body.classList.add("light-theme");
  }

  window.toggleTheme = function () {
    body.classList.toggle("light-theme");
    const isLight = body.classList.contains("light-theme");
    localStorage.setItem(THEME_KEY, isLight ? "light" : "dark");
  };

  window.validateAuthForm = function (formId) {
    const form = document.getElementById(formId);
    if (!form) return true;
    const inputs = form.querySelectorAll("input[required], select[required]");
    for (const el of inputs) {
      if (!el.value || !el.value.trim()) {
        alert("Kripya sabhi required fields sahi se bharein.");
        el.focus();
        return false;
      }
    }
    return true;
  };
})();
