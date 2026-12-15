# -*- coding: utf-8 -*-
# Propiedad de Taller Creativo EK · diciembre de 2026
# Desarrollado por Luis Alan Álvarez Ramírez
import sys
sys.stdout.reconfigure(encoding="utf-8")
from playwright.sync_api import sync_playwright

BASE = "http://localhost:3000"
errores = []

with sync_playwright() as p:
    browser = p.chromium.launch(channel="msedge", headless=True)
    page = browser.new_page(viewport={"width": 1400, "height": 950})
    page.on("console", lambda m: errores.append(m.text) if m.type == "error" else None)

    page.goto(BASE + "/admin/", wait_until="domcontentloaded")
    page.wait_for_timeout(1200)
    page.fill("#login-email", "admin@ek.com")
    page.fill("#login-pass", "admin123")
    page.click("#btn-login")
    page.wait_for_selector("#vista-app:not([hidden])", timeout=10000)
    page.wait_for_timeout(2500)
    print("Sesión:", page.locator("#usuario-nombre").inner_text().strip())
    print("Sección:", page.locator("#titulo-seccion").inner_text().strip())

    page.click('a[data-sec="productos"]')
    page.wait_for_timeout(2500)
    filas = page.locator("#contenido table tbody tr").count()
    print("Filas de productos en el panel:", filas)
    page.screenshot(path="build/_panel.png", full_page=False)

    browser.close()

print("Errores de consola:", len(errores))
for e in errores[:10]:
    print(" -", e[:200])
