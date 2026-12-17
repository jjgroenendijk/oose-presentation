// Frontend layer: shows the trees and sends new ones to the controller.
const table = document.querySelector("#trees");
const form = document.querySelector("form");

async function showTrees() {
  const trees = await (await fetch("/api/trees")).json();
  table.replaceChildren();
  for (const tree of trees) {
    const row = table.insertRow();
    for (const value of [tree.id, tree.species, tree.location, tree.planted]) {
      row.insertCell().textContent = value;
    }
  }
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
