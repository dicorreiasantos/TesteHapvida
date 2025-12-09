-- Remove a tabela, a trigger e a sequence, se existirem.
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE TB_CLIENTE CASCADE CONSTRAINTS';
END;
/

-- Tenta remover a sequence
BEGIN
   EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_CLIENTE';
END;
/