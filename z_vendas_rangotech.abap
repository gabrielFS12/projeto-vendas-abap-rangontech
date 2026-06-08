*&---------------------------------------------------------------------*
*& Report Z_VENDAS_RANGOTECH
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Z_VENDAS_RANGOTECH.

*&---------------------------------------------------------------------*
*&  Estrutura de dados
*&---------------------------------------------------------------------*
TYPES: BEGIN OF ty_venda,
         cliente     TYPE string,
         produto     TYPE string,
         quantidade  TYPE i,
         valor_bruto TYPE p DECIMALS 2,
         desconto    TYPE p DECIMALS 2,
         valor_final TYPE p DECIMALS 2,
       END OF ty_venda.

*&---------------------------------------------------------------------*
*&  Tela de Sele��o
*&---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK Descreva WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_nome TYPE string,
              p_quant TYPE I.
SELECTION-SCREEN END OF BLOCK Descreva.

SELECTION-SCREEN BEGIN OF BLOCK Seleciona-produto WITH FRAME TITLE TEXT-001.
  PARAMETERS: r_prod_a RADIOBUTTON GROUP a DEFAULT 'X',
              r_prod_b RADIOBUTTON GROUP a,
              r_prod_c RADIOBUTTON GROUP a.
SELECTION-SCREEN END OF BLOCK Seleciona-produto.

*&---------------------------------------------------------------------*
*&  Declara��o de Tabelas Internas e Work Area
*&---------------------------------------------------------------------*
DATA: t_vendas TYPE TABLE OF ty_venda,
      w_vendas TYPE ty_venda.

CONSTANTS: c_prod_a(12) TYPE p DECIMALS 2 VALUE '10.00',
           c_prod_b(12) TYPE p DECIMALS 2 VALUE '20.50',
           c_prod_c(12) TYPE p DECIMALS 2 VALUE '30.00'.

*&---------------------------------------------------------------------*
*&  Evento de Valida��o
*&---------------------------------------------------------------------*

AT SELECTION-SCREEN.

PERFORM f_valida_dados.


*&---------------------------------------------------------------------*
*&                                Execu��o
*&---------------------------------------------------------------------*
START-OF-SELECTION.

PERFORM f_processo_venda.
PERFORM f_exibir_relatorio.

*&---------------------------------------------------------------------*
*&      Form  F_VALIDA_DADOS
*&---------------------------------------------------------------------*

FORM F_VALIDA_DADOS .
  IF p_nome IS INITIAL OR p_quant <= 0.
    MESSAGE 'Nome do cliente e a quantidade precisa ser informada' TYPE 'I' DISPLAY LIKE 'E'.
    STOP.
  ELSEIF p_nome CA '0123456789'.
    MESSAGE 'Nome do cliente n�o pode ter n�meros!' TYPE 'I' DISPLAY LIKE 'E'.
    STOP.
   ENDIF.
ENDFORM.


*&---------------------------------------------------------------------*
*&      Form  F_PROCESSO_VENDA
*----------------------------------------------------------------------*

FORM F_PROCESSO_VENDA .
  w_vendas-cliente   = p_nome.
  w_vendas-quantidade = p_quant.

  CASE 'X'.
    WHEN r_prod_a.
      w_vendas-produto = 'Produto A'.
      w_vendas-valor_bruto = p_quant * c_prod_a.
    WHEN r_prod_b.
      w_vendas-produto = 'Produto B'.
      w_vendas-valor_bruto = p_quant * c_prod_B.
    WHEN r_prod_c.
      w_vendas-produto = 'Produto C'.
      w_vendas-valor_bruto = p_quant * c_prod_c.
  ENDCASE.

  IF w_vendas-valor_bruto >= 200.
    w_vendas-desconto = ( w_vendas-valor_bruto * 15 ) / 100.
  ELSEIF w_vendas-valor_bruto >= 100.
    w_vendas-desconto = ( w_vendas-valor_bruto * 10 ) / 100.
  ENDIF.

  w_vendas-valor_final = w_vendas-valor_bruto - w_vendas-desconto.

  APPEND w_vendas TO t_vendas.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_EXIBIR_RELATORIO
*&---------------------------------------------------------------------*

FORM F_EXIBIR_RELATORIO .
  WRITE: /2(80) 'RELAT�RIO DE VENDAS' COLOR COL_HEADING.
  NEW-LINE.

    LOOP AT t_vendas INTO w_vendas.
      WRITE:                  / 'Cliente:        ', w_vendas-cliente,
                              / 'Produto:        ', w_vendas-produto,
                              / 'Quantidade:     ', w_vendas-quantidade,
                              / 'Valor Bruto:    ', w_vendas-valor_bruto CURRENCY 'BRL'.
      IF w_vendas-desconto > 0.
                       WRITE: / 'Desconto:       ', w_vendas-desconto COLOR COL_POSITIVE.
      ELSE.
                       WRITE: / 'Desconto:       ', w_vendas-desconto COLOR COL_NEGATIVE.
      ENDIF.
                       WRITE: / 'Valor Final:    ', w_vendas-valor_final COLOR COL_TOTAL.
      NEW-LINE.
  ENDLOOP.
ENDFORM.
