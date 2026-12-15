# -*- coding: utf-8 -*-
# Propiedad de Taller Creativo EK · diciembre de 2026
# Desarrollado por Luis Alan Álvarez Ramírez
import sys
sys.stdout.reconfigure(encoding="utf-8")
from playwright.sync_api import sync_playwright

BASE = "http://localhost:3000"
errores = []
fallos = []

with sync_playwright() as p:
    browser = p.chromium.launch(channel="msedge", headless=True)
    page = browser.new_page(viewport={"width": 1280, "height": 900})
    page.on("console", lambda m: errores.append(m.text) if m.type == "error" else None)
    page.on("requestfailed", lambda r: fallos.append(r.url + " :: " + str(r.failure)))

    page.goto(BASE + "/", wait_until="domcontentloaded")
    page.wait_for_timeout(3500)
    print("Home título:", page.title())
    print("Home tarjetas:", page.locator(".ek-card").count())
    print("Home productos en DOM:", page.locator("[data-slug]").count())
    page.screenshot(path="build/_home.png", full_page=False)

    page.goto(BASE + "/tienda.html", wait_until="domcontentloaded")
    page.wait_for_timeout(3000)
    print("Tienda tarjetas:", page.locator(".ek-card").count())
    print("Tienda filtros:", page.locator("#ek-filtros-top").count())
    page.screenshot(path="build/_tienda.png", full_page=False)

    # Una ficha de producto real (primer enlace de tarjeta)
    href = page.locator(".ek-card a").first.get_attribute("href")
    if href:
        page.goto(BASE + "/" + href.lstrip("/"), wait_until="domcontentloaded")
        page.wait_for_timeout(2500)
        print("Ficha:", href, "| título:", page.title())
        print("Ficha botón WhatsApp:", page.locator(".ek-btn--wa").count())

    page.goto(BASE + "/admin/", wait_until="domcontentloaded")
    page.wait_for_timeout(2500)
    print("Admin login visible:", page.locator("#vista-login").is_visible() if page.locator("#vista-login").count() else "sin #vista-login")
    page.screenshot(path="build/_admin.png", full_page=False)

    browser.close()

print("\nErrores de consola:", len(errores))
for e in errores[:10]:
    print(" -", e[:200])
print("Peticiones fallidas:", len(fallos))
for f in fallos[:10]:
    print(" -", f[:200])
