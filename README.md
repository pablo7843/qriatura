# 📱🔍 QR Shield – Escáner inteligente de códigos QR maliciosos
_Un proyecto multiplataforma desarrollado con Flutter para detectar URLs sospechosas, phishing y ataques mediante QR codes._

---

## 🛡️ Descripción del proyecto

**QR Shield** es una aplicación móvil que permite escanear códigos QR y analizar de forma inteligente el contenido de la URL para determinar si puede ser maliciosa o peligrosa.

Su objetivo es ayudar a usuarios y empresas a protegerse de ataques de **phishing**, **ingeniería social**, **URLs fraudulentas** y otros métodos de ataque basados en QR.


---

## 🚀 Características principales (MVP)

- 📷 Escaneo de códigos QR mediante la cámara del dispositivo  
- 🔍 Análisis de riesgos de la URL usando heurísticas locales:
  - URLs excesivamente largas  
  - Dominios sospechosos o parecidos a marcas conocidas  
  - Caracteres Unicode (homoglifs)  
  - Uso de acortadores  
  - IPs en lugar de dominios  
- 🟢🟡🔴 Sistema de puntuación de riesgo  
- 📜 Historial local de escaneos  
- 🌓 Interfaz moderna con dark/light mode  

---

## 🧠 Tecnologías utilizadas

- **Flutter** (Dart)  
- **qr_code_scanner** para lectura de QR  
- **Provider / Riverpod** (a decidir)  
- **SQLite** para historial local  
- **Material 3** para diseño visual  

---

## 🧪 Sistema de análisis de seguridad

La aplicación calcula una puntuación de riesgo basada en diversas heurísticas:

| Indicador | Riesgo |
|----------|--------|
| URL > 120 caracteres | 🟡 Medio |
| Dominio con números sospechosos | 🟡 Medio |
| Caracteres Unicode (homoglifs) | 🔴 Alto |
| Uso de IP en vez de dominio | 🔴 Alto |
| Uso de acortadores (bit.ly, tinyurl) | 🟡 Medio |
| Palabras como “login”, “secure”, “verify” | 🟡/🔴 Medio-Alto |

**Resultado final:**
- **Seguro** (0–30)  
- **Dudoso** (31–60)  
- **Peligroso** (61–100)  

---

## 📚 Roadmap

### ✔ Fase 1 — MVP
- [ ] Escaneo QR  
- [ ] Análisis básico de URL  
- [ ] Mostrar puntuación de riesgo  
- [ ] Historial local  

### 🔜 Fase 2 — Funcionalidades avanzadas
- [ ] Expansión de URLs acortadas  
- [ ] Comparación con listas negras offline  
- [ ] Exportar informes  
- [ ] Modo de escaneo continuo  

### 💡 Fase 3 — Extras
- [ ] Versión web (Flutter Web)  
- [ ] Dashboard administrador  

---

## 🧑‍💻 Objetivo del proyecto

Este proyecto busca demostrar mis capacidades en:

- Desarrollo móvil multiplataforma  
- Programación en Flutter y Dart  
- Diseño de interfaces modernas  
- Ciberseguridad aplicada a aplicaciones móviles  
- Análisis de URLs y heurísticas de riesgo  
- Buenas prácticas de desarrollo  

---

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas!  
Si tienes ideas, mejoras o encuentras algún bug, no dudes en abrir un issue o pull request.

---

## 📩 Contacto

**Desarrollador:** *Pablo Climent*  
**Email:** *pablosanfelix8@gmail.com*  
**LinkedIn :** *https://www.linkedin.com/in/pablo-climent-sanf%C3%A9lix-1b5a77385/*  

---

## ⭐ ¿Te gusta el proyecto? ¡Dale una estrella!
