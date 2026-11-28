// Update the featured export and its source label together using the selected thumbnail.
const gallery = document.querySelector(".filmstrip");
const featured = document.querySelector("#featured-image");
const type = document.querySelector("#featured-type");
const title = document.querySelector("#featured-title");
const download = document.querySelector("#media-export");

gallery.addEventListener("click", (event) => {
  const next = event.target.closest("button");
  if (!next || next.getAttribute("aria-pressed") === "true") {
    return;
  }

  const { exportPath, alt, kind, label } = next.dataset;
  gallery.querySelector('[aria-pressed="true"]').setAttribute("aria-pressed", "false");
  next.setAttribute("aria-pressed", "true");
  featured.src = exportPath;
  featured.alt = alt;
  type.textContent = kind;
  type.dataset.play = String(kind === "Studio gameplay");
  title.textContent = label;
  download.href = exportPath;
});
