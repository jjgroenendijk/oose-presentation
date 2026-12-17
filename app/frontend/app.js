// Frontend layer: shows the trees and sends new ones to the controller.
const list = document.querySelector("#trees");
const form = document.querySelector("form");

async function showTrees() {
  const trees = await (await fetch("/api/trees")).json();
  list.replaceChildren(...trees.map((tree) => {
    const item = document.createElement("li");
    item.textContent = `${tree.name} (${tree.species})`;
    return item;
  }));
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  await fetch("/api/trees", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(Object.fromEntries(new FormData(form))),
  });
  form.reset();
  showTrees();
});

showTrees();
