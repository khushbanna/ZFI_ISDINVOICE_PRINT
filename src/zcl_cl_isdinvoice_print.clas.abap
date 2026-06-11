class ZCL_CL_ISDINVOICE_PRINT definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .
  class-METHODS : READ_POST IMPORTING VALUE(COMPANYCODE) TYPE STRING
                                     VALUE(FISCALYEAR)  TYPE STRING
                                     VALUE(ACCOUNTINGDOCUMENT) TYPE STRING
                                     VALUE(POSTINGDATE) TYPE STRING
                           RETURNING VALUE(RESULT12) TYPE STRING
                           RAISING cx_static_check .

   CLASS-DATA : COMPANYCODE TYPE STRING ,
                FISCALYEAR  TYPE STRING ,
                ACCOUNTINGDOCUMENT TYPE STRING ,
                POSTINGDATE TYPE STRING .

protected section.
private section.
ENDCLASS.



CLASS ZCL_CL_ISDINVOICE_PRINT IMPLEMENTATION.


  method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

  DATA(req) = request->get_form_fields(  ).
companycode         = value #( req[ name = 'compnaycode' ]-value optional ) .
FISCALYEAR          = value #( req[ name = 'fiscalyear' ]-value optional ) .
ACCOUNTINGDOCUMENT  = value #( req[ name = 'documentnumber' ]-value optional ) .
POSTINGDATE         = value #( req[ name = 'postingdate' ]-value optional ) .


try.
data(pdf) = read_post( COMPANYCODE = companycode  FISCALYEAR = FISCALYEAR  ACCOUNTINGDOCUMENT = ACCOUNTINGDOCUMENT
                       POSTINGDATE = POSTINGDATE ) .
  catch cx_static_check.

endtry.
response->set_text( pdf ).


  endmethod.


  METHOD read_post .

REPLACE ALL OCCURRENCES OF '-' in postingdate WITH '' .

  SELECT
  A~DOCUMENTREFERENCEID ,
  A~POSTINGDATE ,
  A~ACCOUNTINGDOCUMENT ,
  A~DOCUMENTDATE ,
  B~TAXCODE AS CGST_TAXCODE ,                                  """ CGST %
    CASE B~TAXCODE
    WHEN 'V1' THEN 5
    WHEN 'V2' THEN 12
    WHEN 'V3' THEN 18
    WHEN 'V4' THEN 28
    WHEN 'V5' THEN 5
    WHEN 'V6' THEN 12
    WHEN 'V7' THEN 18
    WHEN 'V8' THEN 28
    ELSE 0
  END AS CGST_RATE ,
  C~AMOUNTINCOMPANYCODECURRENCY AS CGST_AMOUNTINCOMCODECURENCY , """ CGST AMOUNT

  D~TAXCODE AS SGST_TAXCODE ,                                    """ SGST %
   CASE D~TAXCODE
    WHEN 'V1' THEN 5
    WHEN 'V2' THEN 12
    WHEN 'V3' THEN 18
    WHEN 'V4' THEN 28
    WHEN 'V5' THEN 5
    WHEN 'V6' THEN 12
    WHEN 'V7' THEN 18
    WHEN 'V8' THEN 28
    ELSE 0
  END AS SGST_RATE ,
  E~AMOUNTINCOMPANYCODECURRENCY AS SGST_AMOUNTINCOMCODECURENCY , """ SGST AMOUNT

  F~TAXCODE AS IGST_TAXCODE ,                                    """ IGST %
   CASE F~TAXCODE
    WHEN 'V1' THEN 5
    WHEN 'V2' THEN 12
    WHEN 'V3' THEN 18
    WHEN 'V4' THEN 28
    WHEN 'V5' THEN 5
    WHEN 'V6' THEN 12
    WHEN 'V7' THEN 18
    WHEN 'V8' THEN 28
    ELSE 0
  END AS IGST_RATE ,
  G~AMOUNTINCOMPANYCODECURRENCY AS IGST_AMOUNTINCOMCODECURENCY   """ IGST AMOUNT

  FROM i_journalentry AS A
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS B ON ( B~COMPANYCODE = A~COMPANYCODE AND B~FISCALYEAR = A~FISCALYEAR AND B~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND B~BUSINESSPLACE EQ 'TISD' AND B~GLACCOUNT EQ '0002191041' ) """CGST %
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS C ON ( C~COMPANYCODE = A~COMPANYCODE AND C~FISCALYEAR = A~FISCALYEAR AND C~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND C~BUSINESSPLACE NE 'TISD' AND C~GLACCOUNT EQ '0002191001' ) """CGST AMOUNT
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS D ON ( D~COMPANYCODE = A~COMPANYCODE AND D~FISCALYEAR = A~FISCALYEAR AND D~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND D~BUSINESSPLACE EQ 'TISD' AND D~GLACCOUNT EQ '0002191042' ) """SGST %
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS E ON ( E~COMPANYCODE = A~COMPANYCODE AND E~FISCALYEAR = A~FISCALYEAR AND E~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND E~BUSINESSPLACE NE 'TISD' AND E~GLACCOUNT EQ '0002191002' ) """SGST AMOUNT
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS F ON ( F~COMPANYCODE = A~COMPANYCODE AND F~FISCALYEAR = A~FISCALYEAR AND F~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND F~BUSINESSPLACE EQ 'TISD' AND F~GLACCOUNT IN ( '0002191043' , '0002191041'   ) ) """IGST %
  LEFT OUTER JOIN I_OPERATIONALACCTGDOCITEM AS G ON ( G~COMPANYCODE = A~COMPANYCODE AND G~FISCALYEAR = A~FISCALYEAR AND G~ACCOUNTINGDOCUMENT = A~ACCOUNTINGDOCUMENT
                                                  AND G~BUSINESSPLACE NE 'TISD' AND G~GLACCOUNT IN ( '0002191003' , '0002191013' , '0002191033' , '0002191023'  ) ) """IGST AMOUNT

  WHERE A~COMPANYCODE        = @companycode
    AND A~FISCALYEAR         = @FISCALYEAR
    AND A~ACCOUNTINGDOCUMENT = @ACCOUNTINGDOCUMENT
    AND A~POSTINGDATE        = @POSTINGDATE
    AND A~AccountingDocumentType EQ 'IS'
     INTO TABLE @DATA(IT_FINAL) .

  SELECT SINGLE H~business_place ,
  H~company_code ,
  H~state ,
  H~city  ,
  H~state_name  ,
  H~address  ,
  H~gstin  ,
  H~pan_no , B~businessplace
   FROM ZFI_ISDINV_TABLE AS H INNER JOIN I_OPERATIONALACCTGDOCITEM AS B ON ( B~businessplace = H~business_place )
  WHERE B~COMPANYCODE = @companycode AND B~FISCALYEAR = @FISCALYEAR AND B~ACCOUNTINGDOCUMENT = @ACCOUNTINGDOCUMENT  INTO @DATA(WA_ADR).

READ TABLE IT_FINAL ASSIGNING FIELD-SYMBOL(<FS>) INDEX 1.
DATA(LV_XML) =
|<form1>| &&
|   <MainSub-Form>| &&
|      <HeaderMain-Subform>| &&
|         <Header-Subform/>| &&
|         <LOGOSUBFORM/>| &&
|         <ADDRESSSUBFORM>| &&
|            <ADDRESS2SUBFORM/>| &&
|         </ADDRESSSUBFORM>| &&
|      </HeaderMain-Subform>| &&
|      <BODYSUBFORM>| &&
|         <SUBFROM1/>| &&


|         <SUBFORM2>| &&
|            <ADDRESS>{ WA_ADR-address }</ADDRESS>| &&
|            <CITY>{ WA_ADR-city }</CITY>| &&
|            <STATECODE>{ WA_ADR-state }</STATECODE>| &&
|            <STATENAME>{ WA_ADR-state_name }</STATENAME>| &&
|            <PANNO.>{ WA_ADR-pan_no }</PANNO.>| &&
|            <GSTIN>{ WA_ADR-gstin }</GSTIN>| &&
|         </SUBFORM2>| &&


*|         <SUBFORM2>| &&
*|            <ADDRESS>{ <FS>-address }</ADDRESS>| &&
*|            <CITY>{ <FS>-city }</CITY>| &&
*|            <STATECODE>{ <FS>-state }</STATECODE>| &&
*|            <STATENAME>{ <FS>-state_name }</STATENAME>| &&
*|            <PANNO.>{ <FS>-pan_no }</PANNO.>| &&
*|            <GSTIN>{ <FS>-gstin }</GSTIN>| &&
*|         </SUBFORM2>| &&

|         <SUBFORM3>| &&
|            <Invoiceno>{ <FS>-DOCUMENTREFERENCEID }</Invoiceno>| &&
|            <Invoicedate>{ <FS>-PostingDate }</Invoicedate>| &&
|            <Accountingdocument>{ <FS>-ACCOUNTINGDOCUMENT }</Accountingdocument>| &&
|            <Invoicetime>{ sy-uzeit }</Invoicetime>| &&
|            <Heading5>{ '' }</Heading5>| &&
|            <Heading5>{ '' }</Heading5>| &&
|            <TimeField1>{ '' }</TimeField1>| &&
|         </SUBFORM3>| &&

|      </BODYSUBFORM>| &&
|      <TABLESUBFORM>| &&
|         <Table1>| &&
|            <ROW1/>| &&
|            <ROW2/>| .

LOOP AT it_final INTO DATA(wa).

  IF wa-igst_rate IS NOT INITIAL
     AND wa-igst_amountincomcodecurency IS NOT INITIAL.
    LV_XML = LV_XML &&
    |<ROW3>| &&
    |  <SNO>{ '' }</SNO>| &&
    |  <DESCRIPTION>ITC DISTRIBUTE</DESCRIPTION>| &&
    |  <Cgstpercent>{ '' }</Cgstpercent>| &&
    |  <Cgstamount>{ '' }</Cgstamount>| &&
    |  <Sgstpercent>{ '' }</Sgstpercent>| &&
    |  <Sgstamount>{ '' }</Sgstamount>| &&
    |  <Igstpercent>{ wa-igst_rate }</Igstpercent>| &&
    |  <Igstamount>{ abs( wa-igst_amountincomcodecurency ) }</Igstamount>| &&
    |  <Total>{ '' }</Total>| &&
    |</ROW3>| .

  ELSE.

    " No IGST → keep CGST & SGST values
    LV_XML = LV_XML &&
    |<ROW3>| &&
    |  <SNO>{ '' }</SNO>| &&
    |  <DESCRIPTION>ITC DISTRIBUTE</DESCRIPTION>| &&
    |  <Cgstpercent>{ wa-cgst_rate / 2 }</Cgstpercent>| &&
    |  <Cgstamount>{ abs( wa-cgst_amountincomcodecurency ) }</Cgstamount>| &&
    |  <Sgstpercent>{ wa-sgst_rate / 2 }</Sgstpercent>| &&
    |  <Sgstamount>{ abs( wa-sgst_amountincomcodecurency ) }</Sgstamount>| &&
    |  <Igstpercent>{ '' }</Igstpercent>| &&
    |  <Igstamount>{ '' }</Igstamount>| &&
    |  <Total>{ '' }</Total>| &&
    |</ROW3>| .

  ENDIF.

ENDLOOP.

*    LOOP AT  it_final INTO DATA(WA) .
*    LV_XML = LV_XML &&
*|            <ROW3>| &&
*|               <SNO>{ '' }</SNO>| &&
*|               <DESCRIPTION>ITC DISTRIBUTE</DESCRIPTION>| &&
*|               <Cgstpercent>{ WA-cgst_rate / 2 }</Cgstpercent>| &&
*|               <Cgstamount>{ abs( WA-CGST_AMOUNTINCOMCODECURENCY )  }</Cgstamount>| &&
*|               <Sgstpercent>{ WA-sgst_rate / 2 }</Sgstpercent>| &&
*|               <Sgstamount>{ abs( WA-SGST_AMOUNTINCOMCODECURENCY ) }</Sgstamount>| &&
*|               <Igstpercent>{ WA-igst_rate  }</Igstpercent>| &&
*|               <Igstamount>{ abs( WA-IGST_AMOUNTINCOMCODECURENCY ) }</Igstamount>| &&
*|               <Total>{ '' }</Total>| &&
*|            </ROW3>| .
*    ENDLOOP.

    lv_xml = lv_xml &&

|            <ROW4/>| &&
|            <ROW5>| &&
|               <amt>4.2</amt>| &&
|            </ROW5>| &&
|            <ROW6>| &&
|            </ROW6>| &&
|         </Table1>| &&
|      </TABLESUBFORM>| &&
|      <Subform4/>| &&
|      <Subform5>| &&
|         <Subform6/>| &&
|         <Subform7/>| &&
|         <Subform8/>| &&
|      </Subform5>| &&
|   </MainSub-Form>| &&
|</form1>| .

 CALL METHOD ycl_test_adobe=>getpdf(
      EXPORTING
        xmldata  = lv_xml
        template = 'ZADOBE_ISDINVOICE'
      RECEIVING
        result   = RESULT12 ).

ENDMETHOD.
ENDCLASS.
