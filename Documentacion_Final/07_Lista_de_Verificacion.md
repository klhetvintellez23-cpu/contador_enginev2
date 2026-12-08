# Lista de verificación de entrega — ContadorEngine

**Fecha de revisión:** 8 de diciembre de 2026  
**Referencias docentes:** `Informe_Tecnico_y_Manual_de_Usuario.pdf` y `INDICACIONES - PROYECTO SEMESTRAL.pdf` (ambos disponibles en la raíz del repositorio).

## Entregables

| Requisito | Estado | Evidencia |
|---|---|---|
| Informe técnico en Word y PDF | Cumplido | `01_Informe_Tecnico.docx`, `01_Informe_Tecnico.pdf` |
| Portada con campos institucionales | Parcial | Los campos universidad, carrera, asignatura, integrantes, docente y fecha están identificados para completar en ambos documentos principales. |
| Índice automático en Word | Cumplido | Campo TOC editable en `01_Informe_Tecnico.docx`; el PDF contiene índice con enlaces internos. |
| Introducción, problema, justificación, objetivos, alcance y solución | Cumplido | Secciones 1–6 del informe. |
| Tecnologías, análisis/diseño, desarrollo e implementación | Cumplido | Secciones 7–9; incluye requerimientos, arquitectura, roles, clases, datos y reglas financieras reales. |
| Casos de uso, flujo, UML, componentes, arquitectura y modelo de datos | Cumplido | `Diagramas/01_componentes` a `Diagramas/06_arquitectura`, en SVG y PNG; anexos del informe. |
| Algoritmos, Big-O, seguridad, rendimiento y mantenibilidad | Cumplido con límites declarados | Secciones 9, 12 y 13 del informe. El análisis Big-O es estático; no se hizo prueba de carga. |
| Pruebas, resultados, conclusiones y recomendaciones | Cumplido | Secciones 10–16 del informe y `06_Pruebas_y_Validacion.docx`. |
| Referencias APA 7 y anexos | Cumplido | Secciones 17–18 del informe. La información bibliográfica ausente en los PDF docentes queda señalada como s. f. |
| Manual de usuario Word y PDF | Cumplido | `02_Manual_de_Usuario.docx`, `02_Manual_de_Usuario.pdf` |
| Propósito, pasos, campos, resultados y solución de problemas | Cumplido | Manual, secciones 1–12 y procedimientos 6.1–6.17. |
| Captura para cada estado importante | Parcial | `Capturas_de_Pantalla/` contiene 16 evidencias reales del sistema. Algunos errores y operaciones no tienen captura; están listados en `Evidencias/Guia_de_capturas.md`. |
| Presentación ejecutiva de 12–15 diapositivas y PDF | Cumplido | `03_Presentacion_Ejecutiva.pptx` y `.pdf`, 15 diapositivas, proporción 16:9. |
| Guion de tres expositores para 15 minutos | Cumplido | `04_Guion_de_Sustentacion.docx`, con cinco minutos por persona y 90 segundos para demo. |
| Preguntas para los integrantes | Cumplido | `05_Preguntas_y_Respuestas.docx`. |
| Matriz de pruebas con entradas, pasos, resultados y evidencia | Cumplido | 17 escenarios en `06_Pruebas_y_Validacion.docx`; incluye campos vacíos, valores incorrectos y flujos normales. Cada fila informa su estado y evidencia. |
| Evaluación de los ocho criterios docentes | Cumplido como evaluación documental | `06_Pruebas_y_Validacion.docx` y secciones 14–15 del informe. Los criterios no tienen ponderación en los materiales recibidos. |

## Criterios del proyecto semestral

| Criterio docente | Estado observado | Fundamento y pendiente |
|---|---|---|
| Funcionalidad | Parcial | Suite automatizada 102/102 y flujos principales documentados; falta aceptación manual de algunos estados y funciones nativas. |
| Usabilidad | Parcial | Manual y navegación adaptable cubiertos por pruebas widget; no se realizó estudio con usuarios externos. |
| Diseño | Parcial | Interfaz y capturas incluidas; no se recibió rúbrica visual ponderada ni evaluación de usuarios. |
| Innovación | Parcial | Se describe el aporte del prototipo sin afirmar novedad de mercado; falta comparación formal con productos existentes. |
| Presentación | Parcial | Deck y guion listos; deben completarse los datos de portada y realizarse la exposición/demo. |
| Pruebas y validación | Parcial | Analyzer, 102 pruebas y builds pasan; quedan capturas de errores y aceptación física de plataforma. |
| Escalabilidad y mantenibilidad | Parcial | Arquitectura y complejidades documentadas; Hive es local y no hay sincronización ni prueba de carga. |
| Implicaciones éticas y sociales | Parcial | Privacidad, decisión humana, ausencia de APC y límites del scoring documentados; no se hizo evaluación formal de impacto. |

## Pendientes antes de entregar

| Pendiente | Impacto | Acción necesaria |
|---|---|---|
| Completar universidad, carrera, asignatura, nombres, docente y fecha de entrega | Portadas todavía tienen marcadores | Editar DOCX y exportar nuevamente los PDF. |
| Confirmar si Supabase era un requisito específico del equipo/docente | El código usa Hive local y no implementa backend ni sincronización | Consultar la especificación del equipo/docente. Los dos PDF recibidos no permiten determinar que Supabase sea obligatorio. |
| Capturar errores de validación, pago/anulación y restauración | Cobertura visual incompleta; algunos escenarios solo constan en pruebas automatizadas | Ejecutar con datos ficticios y añadir las capturas reales que falten. |
| Probar en dispositivo móvil y verificar autenticación/notificaciones nativas | Las capturas móviles son renders de widgets; no prueban hardware ni permisos del sistema | Realizar aceptación en un teléfono objetivo si está disponible. |
| Completar contacto/soporte del manual | Los datos institucionales y de soporte son desconocidos | Añadir el contacto que el equipo decida publicar. |

## Reglas financieras y datos de demostración

- El valor predeterminado de **40% para `maxDti`** es una estimación configurable del prototipo. No se presenta como umbral docente, regla legal ni recomendación bancaria.
- Las capturas usan datos ficticios. No incluyen credenciales reales ni información de usuarios.
- La aplicación no consulta APC, bancos ni aseguradoras y no transfiere fondos.

## Validación de archivos

- Los cinco DOCX se abrieron en Word; el informe contiene 9 imágenes incrustadas y el manual 18.
- Los PDF abren y tienen 16 páginas (informe), 22 páginas (manual) y 15 páginas (presentación).
- Se revisaron hojas visuales de todas las páginas del informe/manual, las 15 diapositivas y los seis diagramas. No se observaron textos desbordados ni imágenes superpuestas.
- Resultados detallados, comandos, corrección del caso temporal y advertencias de build: `Evidencias/Registro_de_validacion.md`.
