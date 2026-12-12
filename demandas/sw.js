// Service worker minimo: permite instalar o app e nao guarda nada em cache,
// entao a pagina e os dados vem sempre atualizados.
self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (e) => e.waitUntil(self.clients.claim()));
self.addEventListener("fetch", (e) => {
  if (e.request.mode === "navigate") {
    e.respondWith(
      fetch(e.request).catch(() =>
        new Response("Sem conexão com a internet. Abra o app de novo quando estiver online.",
          { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" } }))
    );
  }
});
