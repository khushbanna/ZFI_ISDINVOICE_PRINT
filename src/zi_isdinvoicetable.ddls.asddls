@EndUserText.label: 'ISD Invoice Table'
@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
define view entity ZI_IsdInvoiceTable
  as select from ZFI_ISDINV_TABLE
  association to parent ZI_IsdInvoiceTable_S as _IsdInvoiceTableAll on $projection.SingletonID = _IsdInvoiceTableAll.SingletonID
{
  key BUSINESS_PLACE as BusinessPlace,
  key COMPANY_CODE as CompanyCode,
  STATE as State,
  CITY as City,
  STATE_NAME as StateName,
  ADDRESS as Address,
  GSTIN as Gstin,
  PAN_NO as PanNo,
  @Consumption.hidden: true
  1 as SingletonID,
  _IsdInvoiceTableAll
  
}
