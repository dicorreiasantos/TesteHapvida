CREATE OR REPLACE PACKAGE PKG_CLIENTE IS

FUNCTION FN_VALIDAR_EMAIL (p_email IN VARCHAR2) RETURN NUMBER;

FUNCTION FN_NORMALIZAR_CEP (p_cep IN VARCHAR2) RETURN VARCHAR2;

PROCEDURE PRC_DELETAR_CLIENTE (PID NUMBER);

PROCEDURE PRC_LISTAR_CLIENTE(P_NOME VARCHAR2, P_EMAIL VARCHAR2, P_RC OUT SYS_REFCURSOR);

END;


CREATE OR REPLACE PACKAGE BODY PKG_CLIENTE IS

/**********************************************
FUNÇÃO PARA VALIDAR EMAIL
DATA_CRIACAO : 09/12/2025
AUTOR: DIEGO CORREIA
**********************************************/
FUNCTION FN_VALIDAR_EMAIL (p_email IN VARCHAR2)
RETURN NUMBER
IS
    v_is_valid NUMBER := 0;
    c_email_regex CONSTANT VARCHAR2(100) := '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,4}$';

BEGIN
    -- 1. Chek se o e-mail não é nulo ou vazio
    IF p_email IS NULL OR TRIM(p_email) IS NULL THEN
        RETURN 0;
    END IF;

    -- 2. Usa a função REGEXP_LIKE para verificar se o e-mail corresponde ao padrão RegEx
    IF REGEXP_LIKE(p_email, c_email_regex, 'i') THEN
        -- O 'i' no final ignora maiúsculas/minúsculas
        v_is_valid := 1;
    ELSE
        v_is_valid := 0;
    END IF;

    -- Retorna 1 (válido) ou 0 (inválido)
    RETURN v_is_valid;

END FN_VALIDAR_EMAIL;


/**********************************************
FUNÇÃO PARA NORMALIZAR NUMERO DO CEP
DATA_CRIACAO : 09/12/2025
AUTOR: DIEGO CORREIA
**********************************************/
FUNCTION FN_NORMALIZAR_CEP (p_cep IN VARCHAR2)
RETURN VARCHAR2
IS
    v_cep_normalizado VARCHAR2(8);
BEGIN
    -- Chek se o CEP de entrada é nulo ou vazio e retorna NULL se for o caso.
    IF p_cep IS NULL OR TRIM(p_cep) IS NULL THEN
        RETURN NULL;
    END IF;

    -- O padrão '[^0-9]' busca por qualquer caractere que não esteja entre 0 e 9.
    v_cep_normalizado := REGEXP_REPLACE(p_cep, '[^0-9]', '');

    IF LENGTH(v_cep_normalizado) = 8 THEN
        RETURN v_cep_normalizado;
    ELSE
        -- Se, após a limpeza, o CEP não tiver 8 dígitos, ele é considerado inválido.
        RETURN NULL;
    END IF;

END FN_NORMALIZAR_CEP;


/**********************************************
PROCEDURE PARA DELETAR CLIENTE 
DATA_CRIACAO : 09/12/2025
AUTOR: DIEGO CORREIA
**********************************************/
PROCEDURE PRC_DELETAR_CLIENTE (PID NUMBER) IS
BEGIN
    
	DELETE FROM TB_CLIENTE
    WHERE ID_CLIENTE = PID;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001,'Nenhum cliente encontrado com o ID ' || PID);
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20003,'Erro ao deletar cliente: ' || SQLERRM);
END;



/**********************************************
PROCEDURE PARA LISTAR CLIENTES
DATA_CRIACAO : 09/12/2025
AUTOR: DIEGO CORREIA
**********************************************/
PROCEDURE PRC_LISTAR_CLIENTE(P_NOME VARCHAR2, P_EMAIL VARCHAR2, P_RC OUT SYS_REFCURSOR) IS

BEGIN
    OPEN P_RC FOR
        SELECT ID_CLIENTE,
               NOME,
               EMAIL,
               FN_NORMALIZAR_CEP(CEP) AS CEP,
               LOGRADOURO,
               BAIRRO,
               CIDADE,
               UF,
               ATIVO
          FROM TB_CLIENTE
         WHERE (P_NOME  IS NULL OR UPPER(NOME)  LIKE UPPER(P_NOME))
           AND (P_EMAIL IS NULL OR LOWER(EMAIL) LIKE LOWER(P_EMAIL));

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(
            -20000,
            'Erro na PRC_LISTAR_CLIENTE: ' || SQLERRM);
END;


END;