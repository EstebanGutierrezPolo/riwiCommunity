import Dashboard from "./pages/dashboard.js";
import Retos from "./pages/retos.js";
import Clan from "./pages/clan.js";
import Perfil from "./pages/perfil.js";
import Leaderboard from "./pages/leaderboard.js";
import Galeria from "./pages/galeria.js";
import Sidebar from "./components/sidebar.js";
import Navbar from "./components/navbar.js";

const routes = {
  "#dashboard": Dashboard,
  "#retos": Retos,
  "#clan": Clan,
  "#perfil": Perfil,
  "#leaderboard": Leaderboard,
  "#galeria": Galeria,
};

function render() {
  const hash = window.location.hash || "#dashboard";
  const View = routes[hash] || Dashboard;

  document.getElementById("app").innerHTML = `
    <div class="flex h-screen">
      ${Sidebar(hash)}
      <div class="flex-1 flex flex-col min-w-0">
        ${Navbar()}
        <main class="flex-1 overflow-y-auto p-6">${View()}</main>
      </div>
    </div>
  `;

  // Re-vincula links con hash (por si se agregan dinámicos en el futuro)
  document.querySelectorAll('a[href^="#"]').forEach(a => {
    a.addEventListener("click", (e) => {
      // navegación normal con hash
    });
  });
}

window.addEventListener("hashchange", render);
window.addEventListener("load", render);