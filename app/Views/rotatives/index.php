<?php use App\Core\{Auth,Http}; $isAdmin=Auth::user()['role']==='administrador'; ?>
<?php if (!$isAdmin): ?><div class="portal-tool-hero"><p class="portal-eyebrow">HERRAMIENTAS OPERATIVAS</p><h1>Rotativos a CSV</h1><p>Selecciona el cuadro semanal y genera tus archivos por ruta. No necesitas cargar códigos: ya están registrados en el sistema.</p></div><?php else: ?><div class="mb-7 text-center max-w-2xl mx-auto"><h2 class="text-lg font-bold text-gray-700">Generación de archivos por ruta</h2><p class="text-sm text-gray-500">Carga el cuadro semanal; los códigos configurados en MySQL se aplican automáticamente.</p></div><?php endif; ?>
<div class="grid gap-6 max-w-3xl w-full mx-auto items-start">
<section class="bg-white rounded-2xl border border-gray-200 shadow-sm p-5 md:p-8 <?= $isAdmin ? '' : 'portal-form-shell' ?>">
<?php if(Auth::can('rotatives.generate')): ?>
<form method="post" action="<?=Http::e(Http::url('/rotativos/generar'))?>" enctype="multipart/form-data" data-ajax class="space-y-5 max-w-2xl mx-auto">
<input type="hidden" name="_csrf" value="<?=Http::e(Http::csrf())?>">
<?php $picker=['name'=>'rotativo','title'=>'Cuadro de rotativos','description'=>'Selecciona la planificación semanal para generar tus CSV.','accept'=>'.xlsx,.xlsm','help'=>'XLSX o XLSM · Un archivo']; require __DIR__.'/../components/file-picker.php'; ?>
<div class="grid sm:grid-cols-2 gap-4"><label class="field">Corredor<select class="input" name="corridor"><option value="Quevedo">Quevedo</option><option value="Santa Martha">Santa Martha</option></select></label>
<label class="field">Día a procesar<select name="day" class="input"><option value="TODOS">Todos los días</option><?php foreach(['Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo'] as $day): ?><option value="<?=Http::e($day)?>"><?=Http::e($day)?></option><?php endforeach;?></select></label></div>
<label class="field">Fecha del lunes de la semana<input class="input" type="date" name="start_date" required value="<?=Http::e(date('Y-m-d',strtotime('monday this week')))?>"></label>
<div class="rounded-xl border border-blue-100 bg-blue-50 p-4 space-y-2">
<label class="field">Horario a aplicar<select name="schedule_mode" class="input" aria-describedby="rotative-schedule-help"><option value="AUTO">Normal del día seleccionado</option><option value="SABADO">Usar horario de sábado</option><option value="DOMINGO">Usar horario de domingo / feriado</option></select></label>
<p id="rotative-schedule-help" class="text-sm text-blue-800" aria-live="polite">Se usa el horario normal de cada día. Las rutas con código compartido SDF mantienen «Sabado y Domingo».</p>
<fieldset id="weekday-codes" class="border-t border-blue-100 pt-3">
<legend class="text-sm font-semibold text-blue-900">Códigos de flota de lunes a viernes</legend>
<div class="grid sm:grid-cols-2 gap-4">
<?php foreach(\App\Services\RotativoService::WEEKDAY_CODES as $line=>$options): ?>
<label class="field">Línea <?=$line?>
<select name="weekday_<?=$line?>" class="input" required>
<option value="">Selecciona un código</option>
<?php foreach($options as $code): ?><option value="<?=$code?>"><?=$code?></option><?php endforeach; ?>
</select></label>
<?php endforeach; ?>
</div>
<p class="text-xs text-gray-600 mt-2">La selección de la línea 18 se aplica a ambos sentidos. Los fines de semana y feriados conservan sus propios códigos.</p>
</fieldset>
<p class="text-xs text-gray-600">La fecha, los buses y los turnos corresponden al día a procesar. Solo cambian el horario y el código de flota. Si seleccionas «Todos los días», el horario elegido se aplica a toda la semana; para un feriado aislado, selecciona ese día.</p>
</div>
<div class="flex items-start gap-3 rounded-lg border border-green-200 bg-green-50 p-3"><i class="fa-solid fa-database text-green-700 mt-1"></i><div><p class="font-semibold text-green-800 text-sm">Códigos de rutas integrados</p><p class="text-sm text-green-700">No necesitas cargar CODIGO_RUTA.xlsx. <?php if(Auth::user()['role']==='administrador'): ?><a href="<?=Http::e(Http::url('/rutas'))?>" class="font-bold underline">Consultar rutas</a><?php endif;?></p></div></div>
<div data-feedback role="alert" class="hidden"></div><button type="submit" class="btn-primary mx-auto flex w-full sm:w-auto min-w-56"><i class="fa-solid fa-file-zipper mr-2"></i>Generar ZIP de rotativos</button>
</form>
<?php else: ?><p class="text-sm text-gray-500">No tienes permisos para generar archivos.</p><?php endif; ?>
<div id="rotative-results" class="hidden mt-7 border-t pt-6"><h3 class="font-bold text-lg">Resultados</h3><p id="rotative-summary" class="text-sm text-gray-500 mt-1"></p><div id="rotative-files" class="flex flex-wrap gap-3 mt-4"></div><div id="rotative-warnings" class="text-sm text-amber-700 mt-4 space-y-1"></div></div>
</section>
<aside class="bg-white border border-gray-200 shadow-sm rounded-xl p-5"><h3 class="font-bold text-gray-800 mb-3"><i class="fa-solid fa-list-check text-blue-600 mr-2"></i>Reglas aplicadas</h3><div class="text-sm text-gray-600 space-y-3"><p><strong>23A / Quevedo:</strong> turnos 4 al 6.</p><p><strong>Línea 19 BY PASS</strong> usa los turnos 1 al 4 en Quevedo y 5 al 8 en Santa Martha.</p><p><strong>23B / Santa Martha:</strong> turnos 6 al 10.</p><p><strong>Fines de semana:</strong> códigos SDF, SF y DF.</p><p>P y RH reservan su Tab en los rangos especiales, pero no generan filas. Se respetan reemplazos (88R, 19R).</p><p><strong>Línea 18:</strong> VIA QUEVEDO KM8 - TERMINAL T. y el sentido de regreso se unifican en LINEA 18.csv. El segundo sentido continúa después del último turno exportado del primero; las filas P/RH al final no crean saltos. La cantidad de turnos depende del día. También se aceptan los nombres anteriores.</p><p>La línea 18 usa L18S el sábado y L18D el domingo. La línea 19 usa L19LV de lunes a viernes y L19SD para el horario de sábado y domingo.</p><p>Si eliges todos los días, el ZIP tendrá una carpeta por fecha.</p></div></aside>
</div>
<?php $js='rotatives'; ?>
