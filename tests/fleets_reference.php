<?php
declare(strict_types=1);
require dirname(__DIR__).'/vendor/autoload.php';
use App\Services\FleetAverageService as F;
use PhpOffice\PhpSpreadsheet\IOFactory;

function checkFleet(bool $condition,string $message): void {if(!$condition)throw new RuntimeException($message);}
$dir=dirname(__DIR__).'/storage/fleet_validation';
$reference=json_decode(file_get_contents($dir.'/expected.json'),true,512,JSON_THROW_ON_ERROR);
foreach($reference['cases'] as $i=>$case){
    $planning=$dir.'/'.$case['planning'];$details=array_map(fn($p)=>$dir.'/'.$p,$case['details']);
    $data=F::liquidations($details);$book=IOFactory::load($planning);
    $rows=F::snapshot($book->getActiveSheet());$plan=F::planning($rows);$book->disconnectWorksheets();
    $result=F::calculate($rows,$plan,$data['data']);
    checkFleet($result['summary']==$case['summary'],"Caso {$i}: resumen diferente al Python");
    checkFleet($result['incidents']==$case['incidents'],"Caso {$i}: incidencias diferentes al Python");
    $output=$dir.'/php_'.$i.'.xlsx';$metrics=F::run($planning,$details,$output);
    foreach($case['metrics'] as $key=>$value)checkFleet($metrics[$key]==$value,"Caso {$i}: métrica {$key} diferente");
    $book=IOFactory::load($output);$ws=$book->getActiveSheet();
    $rows=[];
    foreach($plan['blocks'] as $index=>$block){
        $route=$case['summary'][$index];
        $last=$block['end']+2+$index;
        for($r=$block['start']+1;$r<=$block['end']+1;$r++)$rows[$r]=$r+$index;
        checkFleet(trim($ws->getCell('A'.($block['title']+1+$index))->getValue())===$route['RUTA'],'Título de ruta');
        foreach(F::DAYS as $d=>$day){
            checkFleet($ws->getCell([3*$d+1,$last])->getValue()==='TOTAL','Etiqueta de total');
            checkFleet($ws->getCell([3*$d+3,$last])->getValue()===$route[$day]['total_pasajeros'],'Total de '.$day);
        }
        checkFleet(abs($ws->getCell("V$last")->getValue()-$route['PROMEDIO_SEMANA'])<0.00001,'Promedio por turno');
        checkFleet(abs($ws->getCell("W$last")->getValue()-$route['TOTAL_SEMANA']/7)<0.00001,'Promedio por día');
    }
    foreach($case['cells'] as [$r,$c,$value])checkFleet($ws->getCell([$c,$rows[$r]??$r])->getValue()===$value,"Caso {$i}: pasajeros diferentes en {$r},{$c}");
    checkFleet($book->getSheetByName('RESUMEN')!==null && $book->getSheetByName('CONTROL')!==null,'Hojas de salida');
    checkFleet($ws->getHighestDataRow()===$plan['cut']+count($plan['blocks']),'Última fila de totales');
    foreach($result['cells'] as $entry){
        $cell=[$entry['col'],$rows[$entry['row']]];
        $color=['REAL'=>'E2F0D9','ESTIMADO'=>'FFF2CC','SIN DATOS'=>'F4CCCC'][$entry['state']];
        checkFleet($ws->getStyle($cell)->getFill()->getStartColor()->getRGB()===$color,'Color de trazabilidad');
    }
    $book->disconnectWorksheets();
    echo "OK {$case['planning']} / {$case['kind']}: ".json_encode($metrics,JSON_UNESCAPED_UNICODE)."\n";
}
echo "OK: equivalencia con Python en métricas, rutas, días, incidencias y celdas exportadas.\n";
