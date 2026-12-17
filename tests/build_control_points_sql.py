"""Generate a standalone MySQL import from the supplied control-point workbook.
Reads the Excel through the established Python importer; does not change the DB.
"""
import importlib.util,sys,json,hashlib
from pathlib import Path
spec=importlib.util.spec_from_file_location('points_source',sys.argv[1]);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
source=Path(sys.argv[2]);rules=m.cargar_reglas_puntos(str(source));_,groups=m.cargar_catalogo_rutas(str(source))
root=Path(__file__).resolve().parents[1]
def quote(value):
    if value is None:return 'NULL'
    if isinstance(value,int):return str(value)
    # Hex UTF-8 literals are independent of NO_BACKSLASH_ESCAPES and quotes.
    return "CONVERT(0x"+str(value).encode('utf-8').hex()+" USING utf8mb4) COLLATE utf8mb4_unicode_ci"
sql=['-- IMPORTAR EN LA BASE DE SISTEMA TOOLS (seleccionarla antes en phpMyAdmin).',
     '-- Fuente: '+source.name,'-- SHA256: '+hashlib.sha256(source.read_bytes()).hexdigest(),
     '-- Hoja1: bases y tarifas de puntos fuera de base. Hoja2: líneas principales y rutas secundarias.',
     '-- No contiene códigos de flota de Rotativos a CSV.',
     '-- Actualiza bases y tarifas del Excel. Conserva enabled, sanción, tolerancia y número de puntos existentes.',
     '-- No elimina líneas, rutas o puntos adicionales. Las rutas del Excel quedan asociadas a su línea principal.',
     '-- Reglas del módulo, NO columnas del Excel: tarifa base $0.50 ($1 para L24), cobro directo $1 para L23A/B,',
     '-- base 8 para L19 (no figura en Hoja1) y tres tolerancias de 1 minuto para L23A.',
     '-- Esas reglas se insertan solo si faltan, respetando ajustes existentes.',
     'SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;', (root/'database/minutes_schema.sql').read_text(encoding='utf-8'),
     'CREATE TABLE IF NOT EXISTS tools_migrations (version VARCHAR(100) PRIMARY KEY, applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB;',
     'START TRANSACTION;']
alias_count=0;point_count=0
for name,aliases in groups.items():
    _,rule=m.buscar_regla_para_ruta_principal(name,rules);code=m.codigo_linea_canonico(name)
    sql += ['-- '+name,
        'INSERT INTO minutes_lines (code,name,base_minutes,base_rate_cents,direct_rate_cents) VALUES ('+', '.join(map(quote,[code,name,rule['base'],100 if code=='24' else 50,100 if code in ('23A','23B') else None]))+') ON DUPLICATE KEY UPDATE name=VALUES(name)'+(', base_minutes=VALUES(base_minutes)' if code!='19' else '')+';',
        'SET @tools_points_line_id = (SELECT id FROM minutes_lines WHERE code='+quote(code)+');']
    for alias in dict.fromkeys(aliases):
        sql += ['INSERT INTO minutes_route_aliases (line_id,name,normalized_name) VALUES (@tools_points_line_id, '+quote(alias)+', '+quote(m.normalizar_para_comparar(alias))+') ON DUPLICATE KEY UPDATE line_id=VALUES(line_id), name=VALUES(name);'];alias_count+=1
    for key,p in rule['puntos_especiales'].items():
        sql += ['-- Punto: '+p['etiqueta'],
            'INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, '+', '.join(map(quote,[p['etiqueta'],key,0,'inherit',round(p['valor']*100),0]))+') ON DUPLICATE KEY UPDATE name=VALUES(name), rate_cents=VALUES(rate_cents);'];point_count+=1
    if code=='23A':
        sql += ['-- Compatibilidad con las tolerancias del módulo existente (no provienen del Excel).']
        for label in m.PUNTOS_TOLERANCIA_LINEA_23A:
            sql += ['INSERT INTO minutes_points (line_id,name,normalized_name,point_number,sanction,rate_cents,tolerance_minutes) VALUES (@tools_points_line_id, '+', '.join(map(quote,[label,m.obtener_nombre_punto(label),0,'inherit',None,1]))+') ON DUPLICATE KEY UPDATE id=id;']
sql += ["INSERT INTO tools_migrations (version) VALUES ('20261119_daily_minutes') ON DUPLICATE KEY UPDATE version=version;",'COMMIT;',
    '-- Verificación: en una carga nueva se esperan 16 líneas, 74 rutas y 22 puntos (19 del Excel + 3 tolerancias).',
    'SELECT l.name AS linea,l.base_minutes AS base_minutos,COUNT(DISTINCT a.id) AS rutas,COUNT(DISTINCT p.id) AS puntos FROM minutes_lines l LEFT JOIN minutes_route_aliases a ON a.line_id=l.id LEFT JOIN minutes_points p ON p.line_id=l.id GROUP BY l.id,l.name,l.base_minutes ORDER BY l.id;']
out=root/'database/importar_puntos_control_20261124.sql';out.write_text('\n\n'.join(sql)+'\n',encoding='utf-8')
print(f'{out.name}: {len(groups)} líneas, {alias_count} rutas, {point_count} puntos del Excel + 3 tolerancias de compatibilidad.')
