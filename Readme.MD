# 9) Entregables: Gestión de Engagements & Opportunities

**Desarrollador:** Jordan Carhuallay Rivasplata  
**Fecha:** 21 de abril de 2026  

---

## 1. Resumen Ejecutivo
Este proyecto comprende el diseño e implementación de una solución técnica en Salesforce orientada a centralizar la gestión entre los objetos **Engagement** (Compromisos) y **Opportunity** (Oportunidades). La solución optimiza la visibilidad operativa y la automatización de procesos mediante el uso de componentes personalizados, lógica de negocio en el backend y herramientas de inteligencia de datos.

## 2. Supuestos y Arquitectura de Datos
* **Modelo de Relación:** Se ha establecido una relación de búsqueda (*Lookup*) de cardinalidad 1:N entre el objeto Engagement y el objeto Opportunity.
* **Vínculo Principal:** Se utiliza el campo personalizado `Related_Engagement__c` en el objeto Opportunity como la llave foránea principal para todas las automatizaciones y agregaciones.
* **Regla de Negocio:** Se ha definido la etapa `Negotiation/Review` como el disparador crítico para la creación de tareas de seguimiento obligatorias.

## 3. Guía de Pruebas y Validación (UAT)

Para verificar el correcto funcionamiento de los componentes implementados (#3–#8), realice las siguientes acciones:

### A. Componente UI y Backend (LWC + Apex) [#3–#6]
* **Procedimiento:** Acceder a cualquier registro del objeto **Engagement**.
* **Resultado esperado:** El componente Lightning (LWC) debe renderizar dinámicamente la lista de oportunidades vinculadas, permitiendo además la ejecución de acciones rápidas mediante el controlador Apex.

### B. Automatización de Procesos (Flow) [#7]
* **Procedimiento:** Cambiar el estado (*Stage*) de una Oportunidad a `Negotiation/Review`, asegurando que el campo `Related Engagement` esté debidamente poblado.
* **Resultado esperado:** El sistema debe generar automáticamente una **Tarea** (*Task*) con el asunto `Prepare proposal`, asignada al registro de Engagement correspondiente para mantener la trazabilidad.

### C. Reportes y Analítica [#8]
* **Procedimiento:** Abrir el reporte personalizado denominado `Engagement Pipeline`.
* **Resultado esperado:** Validación de la agregación del campo `Amount` (Monto) totalizado y agrupado por el estado del compromiso mediante un gráfico de barras funcional.

### D. Productividad y Vistas de Lista
* **Procedimiento:** Acceder a la vista de lista `All Engagements`.
* **Resultado esperado:** Visualización del gráfico nativo de la vista de lista y confirmación de que las actividades (llamadas, correos o eventos) registradas en el *Activity Timeline* persisten correctamente.

## Rutas de código fuente
- LWC: [force-app/main/default/lwc/engagementSummary](force-app/main/default/lwc/engagementSummary)
- Apex: [force-app/main/default/classes/EngagementController.cls](force-app/main/default/classes/EngagementController.cls)

## Activos configurados
- Reporte: `Engagement Pipeline`
- Vista de lista: `All Engagements`

## Capturas
1. Página de registro de Engagement con el LWC visible.
	- ![Integración UI](Integracion_UI.png)

2. Registro de call, email o event.
	- ![Registro de actividades](Registro_Actividades.png)

3. Ejecución del Flow.
	- ![Éxito de automatización](Exito_Automatizacion.png)

4. Reporte `Engagement Pipeline` con su gráfico.
	- ![Análisis de datos](Analisis_Datos.png)

5. Vista de lista `All Engagements` con gráfico.
	- ![Gráfico de vista de lista](Grafico_Vista_Lista.png)