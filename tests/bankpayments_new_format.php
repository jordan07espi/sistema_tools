<?php
declare(strict_types=1);
require dirname(__DIR__).'/vendor/autoload.php';
use App\Services\BankPaymentsService as B;
use PhpOffice\PhpSpreadsheet\{IOFactory,Writer\Xlsx};
$dir=dirname(__DIR__).'/storage/bank_validation';
$source=$dir.'/payments_dec03.xlsx';$rows=B::readPayments($source);
if(!$rows||array_unique(array_column($rows,'hoja'))!==['Pagos del aplicativo'])throw new RuntimeException('Debe leer los pagos bancarios del aplicativo');
// Mismo archivo con la cabecera anterior: el contenido leído debe ser idéntico.
$book=IOFactory::load($source);$book->getSheetByName('Pagos del aplicativo')->setCellValue('G1','Valor total');$temporary=tempnam(sys_get_temp_dir(),'bank_header_');
try{(new Xlsx($book))->save($temporary);if(B::readPayments($temporary)!==$rows)throw new RuntimeException('La nueva cabecera alteró los valores leídos');}
finally{$book->disconnectWorksheets();unlink($temporary);}
$result=B::run($source,[['path'=>$dir.'/bank_november.xlsx','name'=>'MOV - PICHINCHA - NOVIEMBRE 2026.xlsx']],$dir.'/CONSOLIDADO_2026-12-03.xlsx');
$export=IOFactory::load($dir.'/CONSOLIDADO_2026-12-03.xlsx');
if($export->getSheetNames()!==['RESUMEN','CONSOLIDADO','NO ENCONTRADOS'])throw new RuntimeException('Hojas de salida');
if($export->getSheetByName('CONSOLIDADO')->getHighestDataRow()!==$result['movimientos']+3)throw new RuntimeException('Conservar movimientos bancarios');
$missing=$export->getSheetByName('NO ENCONTRADOS');$suggestions=0;$started=false;
for($r=4;$r<=$missing->getHighestDataRow();$r++){
    $hasSuggestion=trim((string)$missing->getCell('H'.$r)->getValue())!=='';
    if($hasSuggestion){$started=true;$suggestions++;if($missing->getStyle('H'.$r)->getFill()->getStartColor()->getRGB()!=='FCE4D6')throw new RuntimeException('Color de sugerencias conservado');}
    elseif($started)throw new RuntimeException('Los posibles errores de tipeo deben quedar juntos al final');
}
if($suggestions!==$result['posibles_tipeo']||$missing->getHighestDataRow()-3!==$result['no_encontrados'])throw new RuntimeException('Conservar todos los registros y sugerencias');
$export->disconnectWorksheets();echo 'OK: compatibilidad de cabeceras, exportación real y reapertura. '.json_encode($result,JSON_UNESCAPED_UNICODE)."\n";
