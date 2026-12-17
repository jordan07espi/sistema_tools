<?php
declare(strict_types=1);
require dirname(__DIR__).'/vendor/autoload.php';
use App\Core\DB;
$pdo=DB::pdo();
// Validación aislada: únicamente tablas temporales con prefijo propio.
$tables=['minutes_lines','minutes_route_aliases','minutes_points','tools_migrations'];
foreach($tables as $table)$pdo->exec('CREATE TEMPORARY TABLE tmp_sql_'.$table.' LIKE '.$table);
$sql=file_get_contents(dirname(__DIR__).'/database/importar_puntos_control_20261124.sql');$sql=preg_replace('/^--[^\r\n]*(?:\r?\n|$)/m','',$sql);
$sql=str_replace($tables,array_map(fn($t)=>'tmp_sql_'.$t,$tables),$sql);
$statements=array_filter(array_map('trim',preg_split('/;\s*(?:\r?\n|$)/',$sql)));
$run=function()use($pdo,$statements){foreach($statements as $statement){if(str_starts_with($statement,'CREATE TABLE'))continue;if(str_starts_with($statement,'SELECT')){$q=$pdo->query($statement);$q->fetchAll();$q->closeCursor();}else $pdo->exec($statement);}};
$check=function(bool $ok,string $message){if(!$ok)throw new RuntimeException($message);};
$run();$run();
foreach(['minutes_lines'=>16,'minutes_route_aliases'=>74,'minutes_points'=>22] as $table=>$count)$check((int)$pdo->query('SELECT COUNT(*) FROM tmp_sql_'.$table)->fetchColumn()===$count,'Conteo/idempotencia '.$table);
$pdo->exec("UPDATE tmp_sql_minutes_points SET sanction='NS',enabled=0,tolerance_minutes=2 WHERE normalized_name='KFC'");
$pdo->exec("UPDATE tmp_sql_minutes_lines SET base_rate_cents=75 WHERE code='16'");
$pdo->exec("DELETE FROM tmp_sql_minutes_points WHERE normalized_name='G AKI'");
$pdo->exec("INSERT INTO tmp_sql_minutes_points(line_id,name,normalized_name) SELECT id,'PUNTO ADICIONAL','PUNTO ADICIONAL' FROM tmp_sql_minutes_lines WHERE code='16'");
$run();
$p=$pdo->query("SELECT * FROM tmp_sql_minutes_points WHERE normalized_name='KFC'")->fetch();$check($p['sanction']==='NS'&&(int)$p['enabled']===0&&(int)$p['tolerance_minutes']===2,'Conserva ajustes manuales');
$check((int)$pdo->query("SELECT base_rate_cents FROM tmp_sql_minutes_lines WHERE code='16'")->fetchColumn()===75,'Conserva tarifa general personalizada');
$check((int)$pdo->query('SELECT COUNT(*) FROM tmp_sql_minutes_points')->fetchColumn()===23,'Repone faltante y conserva punto adicional');
$check((int)$pdo->query('SELECT COUNT(*) FROM tmp_sql_minutes_points p LEFT JOIN tmp_sql_minutes_lines l ON l.id=p.line_id WHERE l.id IS NULL')->fetchColumn()===0,'Sin puntos huérfanos');
echo "OK: SQL importado dos veces en tablas temporales; 16 líneas, 74 rutas, 22 puntos. Recupera faltantes y conserva ajustes y puntos adicionales. Base real sin cambios.\n";
