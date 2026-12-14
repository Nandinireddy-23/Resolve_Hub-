const menuToggle = document.getElementById("menuToggle");
const navLinks = document.getElementById("navLinks");

menuToggle?.addEventListener("click", () => {
  const isOpen = navLinks.classList.toggle("open");
  menuToggle.setAttribute("aria-expanded", String(isOpen));
  menuToggle.setAttribute("aria-label", isOpen ? "Close navigation" : "Open navigation");
});

navLinks?.querySelectorAll("a").forEach((link) => {
  link.addEventListener("click", () => {
    navLinks.classList.remove("open");
    menuToggle?.setAttribute("aria-expanded", "false");
  });
});

document.getElementById("year").textContent = new Date().getFullYear();

const trackForm = document.getElementById("trackForm");
trackForm?.addEventListener("submit", async (event) => {
  event.preventDefault();
  const ref = document.getElementById("complaintRef").value.trim();
  const message = document.getElementById("trackMessage");

  if (!/^RH-\d{4}-\d{5,}$/.test(ref)) {
    message.textContent = "Enter a valid reference, for example RH-2026-00125.";
    return;
  }

  message.textContent = "Complaint tracking will be enabled after the authentication and tracking modules are connected.";
});
// Dynamic greeting based on the time
function updateGreeting() {
  const greetingElement = document.getElementById("greetingText");

  if (!greetingElement) return;

  const currentHour = new Date().getHours();

  if (currentHour >= 5 && currentHour < 12) {
    greetingElement.textContent = "Good morning";
  } else if (currentHour >= 12 && currentHour < 17) {
    greetingElement.textContent = "Good afternoon";
  } else {
    greetingElement.textContent = "Good evening";
  }
}

updateGreeting();