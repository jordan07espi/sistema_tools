<?php
declare(strict_types=1);
require __DIR__.'/rotatives_update.php';
use App\Services\RouteRepository;
use App\Services\RotativoService;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use PhpOffice\PhpSpreadsheet\Writer\Xlsx;
$catalog=RouteRepository::settings();
$line17='LINEA 17 UTE ,QUEZADA -PORTAL';
$selectionRows=array_merge(block($line17,2),block($out,2),block($back,2));
foreach(['L17ABLV','L17-11U'] as $c17)foreach(['L18LV','L18-23'] as $c18){
    $choice=['weekday_17'=>$c17,'weekday_18'=>$c18];
    foreach(['AUTO'=>[$c17,$c18],'SABADO'=>['L17ABS','L18S'],'DOMINGO'=>['L17ABD','L18D']] as $mode=>[$a,$b]){
        $csvs=RotativoService::generate($selectionRows,$catalog['codes'],$settings+$choice+['schedule_mode'=>$mode],$catalog)['files'];
        ensure(str_contains($csvs[$line17.'.csv'],"flota;;;$a\nturno;1;L17AB;"),'Código línea 17 '.$a);
        ensure(str_contains($csvs['LINEA 18.csv'],"flota;;;$b\nturno;1;L18;") && str_contains($csvs['LINEA 18.csv'],'turno;4;L18;'),'Ambos sentidos línea 18 '.$b);
    }
}
foreach([[],['weekday_17'=>'L17-11U'],['weekday_17'=>'L18LV','weekday_18'=>'L18LV']] as $invalid){
    try{RotativoService::weekdayCodes($settings,$invalid);throw new RuntimeException('Selección inválida aceptada');}
    catch(InvalidArgumentException $e){}
}
$names=array_column($catalog['codes'],0);
ensure(in_array(['LINEA 19 BY PASS','L19LV','L19SD','','','L19'],$catalog['codes'],true),'Catálogo L19SD');
foreach([$out,$back,'LINEA 19 BY PASS'] as $name)ensure(in_array($name,$names,true),'Catálogo actualizado: '.$name);
$book=new Spreadsheet();
$book->getActiveSheet()->setTitle('Hoja1')->fromArray($rows,null,'A1');
$path=tempnam(sys_get_temp_dir(),'rotatives_');
try {
    (new Xlsx($book))->save($path);
    $result=RotativoService::runWithDatabase($path,array_merge($settings,['day'=>'TODOS']));
    ensure(count($result['files'])===14 && $result['days']===7,'Siete días y dos rutas');
    ensure($result['date']==='2026-12-28_AL_2027-01-03','Rango semanal');
    ensure(!$result['warnings'],'Sin advertencias en lectura XLSX/MySQL');
    $santa=RotativoService::runWithDatabase($path,array_merge($settings,['day'=>'TODOS','corridor'=>'Santa Martha']));
    ensure(count($santa['files'])===14&&$santa['days']===7,'Semana Santa Martha');
    foreach($santa['files'] as $name=>$csv)if(str_ends_with($name,'LINEA 19 BY PASS.csv')){
        ensure(str_contains($csv,'turno;5;L19;EJE088')&&str_contains($csv,'turno;8;L19;EJE004'),'L19 Santa Martha Tabs 5–8 todos los días');
        ensure(!str_contains($csv,'turno;1;L19;'),'Santa Martha no reinicia L19 en 1');
    }
    $zipPath=tempnam(sys_get_temp_dir(),'rotatives_zip_');
    try {
        $zip=new ZipArchive();
        ensure($zip->open($zipPath,ZipArchive::OVERWRITE)===true,'Abrir ZIP');
        foreach($result['files'] as $name=>$contents)$zip->addFromString($name,$contents);
        $zip->close();
        ensure($zip->open($zipPath)===true && $zip->numFiles===14,'Reabrir ZIP con 14 archivos');
        ensure(str_contains($zip->getFromName('2027-01-03_DOMINGO/LINEA 19 BY PASS.csv'),'flota;;;L19SD'),'CSV domingo dentro del ZIP');
        $zip->close();
    } finally {unlink($zipPath);}
} finally {$book->disconnectWorksheets();unlink($path);}
echo "OK: catálogo MySQL, carga XLSX, semana completa y ZIP de 14 CSV.\n";
