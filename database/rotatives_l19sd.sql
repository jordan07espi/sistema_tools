UPDATE routes
SET code_weekend = 'L19SD', code_saturday = '', code_sunday = ''
WHERE normalized_name = 'LINEA 19 BY PASS'
  AND (code_weekend <> 'L19SD' OR code_saturday <> '' OR code_sunday <> '');
