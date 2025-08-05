// VISOR PDF 2025 Adapatado a MdiChildFolder



#include "Fivewin.ch"
#include "MdiChildFolder.ch"

STATIC cVar1,cVar2,cVar3
STATIC oGet1, oGet2, oGet3


FUNCTION PDF2025(acFile,cOpcion,aPersonalizado,oApp,oWndPrincipal)   // cOpcion=modo de arranque   aPersonalizado=array de ficheros que se abren automaticamnete


LOCAL oWnd
LOCAL oFont, oFont2
LOCAL oFolder
LOCAL oActivex
LOCAL cArchivo:=""                      // nombre del archivo en la solapa 1
LOCAL oBar, oBtn1, oBtn2, oBtn3, oBtn4
LOCAL aPersonalizados:={}
LOCAL oBrwHist
LOCAL N:=0
LOCAL aRecientes:={ {"",""} }
LOCAL oBrw2
LOCAL oImagenF1, oImagenF2



IF VALTYPE(acFile)="NIL" .OR. VALTYPE(acFile)="U"
   AADD(aPersonalizados, { "", "" } )
ENDIF

// pruebas personalizados
acFile:={}
aadd(acFile,"new.PDF")
aadd(acFile,"web.PDF")

IF VALTYPE(acFile)="A"
   cArchivo:=acFile[1]
   aPersonalizados:={}
   FOR N=1 TO LEN(acFile)
      AADD(aPersonalizados, { cFileName(acFile[n]), acFile[n] } )
   NEXT N
ENDIF
IF VALTYPE(acFile)="C"
   cArchivo:=acFile
   aPersonalizados:={}
   AADD(aPersonalizados, { cFileName(acFile), acFile } )
ENDIF




DEFINE FONT oFont  NAME "Segoe UI Light" SIZE 0,-16
DEFINE FONT oFont2 NAME "Segoe UI Light" SIZE 0,-12


DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Visor Pdf"

   oBar := TBar():NewAt( 41+oWnd:nTopFolderPosition, 0, 1440, 30,,, oWnd, .F.,,,.F. )
   oBar:SetColor(CLR_BLACK,RGB(240,240,240))
   oBar:bRClicked := { | a,b | oWnd:MenuFolders(,a+40,b) }   // cambia el menu de la TBAR por el menu de la App
   Botones_generales(oBar,oWndPrincipal,oApp)

   @76,0   IMAGE FILE "LINEA_HORIZONTAL.JPG" NOBORDER SIZE 2000,1 OF oWnd PIXEL
   @0,160 BTNBMP oBtn1 OF oBar FILE "ABRIR.BMP"  SIZE 30,30 NOBORDER TRANSPARENT TOOLTIP "Abrir archivo (pdf)" ACTION MsgInfo("No se ha desarrollada nada para esta demo")
   @10,210 SAY "Archivo" OF oBar SIZE 50,30 FONT oFont2 PIXEL COLOR CLR_BLUE
   @10,515 SAY "Fecha"   OF oBar SIZE 50,30 FONT oFont2 PIXEL COLOR CLR_BLUE
   @10,630 SAY "Tamaño"  OF oBar SIZE 50,30 FONT oFont2 PIXEL COLOR CLR_BLUE

   @08,255 GET oGet1 VAR cVar1 OF oBar SIZE 250,22 FONT oFont2 PIXEL COLOR CLR_BLACK UPDATE
   oGet1:Disable()
   @08,550 GET oGet2 VAR cVar2 OF oBar SIZE 070,22 FONT oFont2 PIXEL COLOR CLR_BLACK UPDATE
   oGet2:Disable()
   @08,675 GET oGet3 VAR cVar3 OF oBar SIZE 090,22 FONT oFont2 PIXEL COLOR CLR_BLACK UPDATE
   oGet3:Disable()


   @78,1 FOLDER oFolder OF oWnd PROMPT "Inicio","Comparado" PIXEL SIZE 100,100 FONT oFont
      @7,265 IMAGE FILE "LINEA_VERTICAL.JPG"   NOBORDER SIZE 1,1500 OF oFolder:aDialogs[1] PIXEL


   @030,5 BTNBMP oBtn2 OF oFolder:aDialogs[1] FILE "abrir.bmp"    UPDATE 2007 TRANSPARENT SIZE 250,35 PROMPT "Abrir pdf" LEFT FONT oFont
   @100,5 BTNBMP oBtn3 OF oFolder:aDialogs[1] FILE "PERSONALIZADO.bmp"    UPDATE 2007 TRANSPARENT SIZE 250,35 PROMPT "Personalizado" LEFT FONT oFont
   @300,5 BTNBMP oBtn4 OF oFolder:aDialogs[1] FILE "RECIENTES.bmp"    UPDATE 2007 TRANSPARENT SIZE 250,35 PROMPT "Recientes" LEFT FONT oFont



      @140,10 IMAGE oImagenF1 FILE "FILTRO_240x140.BMP" SIZE 240,140 PIXEL OF oFolder:aDialogs[1] NOBORDER
       oBrwHist:=TxBrowse():New(oImagenF1)
       oBrwHist:nDataLines := 1
       oBrwHist:SetArray(aPersonalizados)
       oBrwHist:nColDividerStyle := LINESTYLE_NOLINES
       oBrwHist:nRowDividerStyle := LINESTYLE_NOLINES
       oBrwHist:nMarqueeStyle    := MARQSTYLE_HIGHLROW
       oBrwHist:nTop     := 20
       oBrwHist:nLeft    := 20
       oBrwHist:nBottom  := 120
       oBrwHist:nRight   := 220
       oBrwHist:nRowHeight := 19
       oBrwHist:oFont    := oFont
       oBrwHist:aCols[1]:cHeader  := "Archivo"
       oBrwHist:aCols[1]:nWidth   := 250
       oBrwHist:lRecordSelector   := .f.
       oBrwHist:lHScroll          := .f.
       oBrwHist:lHeader           := .f.
       oBrwHist:bChange:={ || ( oActiveX:=carga(aPersonalizados[oBrwHist:nArrayAt,2],oActiveX) ) }
       oBrwHist:nStyle := nOr( WS_CHILD, WS_VISIBLE, WS_TABSTOP )     // no muestra el borde exterior
       oBrwHist:CreateFromCode()




      @340,10 IMAGE oImagenF2 FILE "FILTRO_240x240.BMP" SIZE 240,240 PIXEL OF oFolder:aDialogs[1] NOBORDER
       oBrw2:=TxBrowse():New(oImagenF2)
       oBrw2:nDataLines := 1
       oBrw2:SetArray(aRecientes)
       oBrw2:nColDividerStyle := LINESTYLE_NOLINES
       oBrw2:nRowDividerStyle := LINESTYLE_NOLINES
       oBrw2:nMarqueeStyle    := MARQSTYLE_HIGHLROW
       oBrw2:nTop     := 20
       oBrw2:nLeft    := 20
       oBrw2:nBottom  := 220
       oBrw2:nRight   := 220
       oBrw2:nRowHeight :=22
       oBrw2:oFont    := oFont
       oBrw2:aCols[1]:cHeader  := "Archivo"
       oBrw2:aCols[1]:nWidth   := 200
       oBrw2:lRecordSelector   := .f.
       oBrw2:lHScroll          := .f.
       oBrw2:lVScroll          := .t.
       oBrw2:lHeader           := .f.
       oBrw2:nStyle := nOr( WS_CHILD, WS_VISIBLE, WS_TABSTOP )
       oBrw2:CreateFromCode()




   // solapa 1
   cArchivo:="new.PDF"
   oActiveX = TActiveX():New( oFolder:aDialogs[1], "acroPDF.PDF.1" ) // Use "AcroPDF.PDF.1" for Acrobat Reader 7
   oActiveX:Do( "LoadFile", cArchivo )
   oActiveX:Do( "SetCurrentPage", 1 )
   oActiveX:Do( "SetShowToolbar", .T. )
   oActiveX:nTop :=7
   oActiveX:nLeft :=267
   oActiveX:nWidth := 1000
   oActiveX:nHeight := 605
   oActiveX:lUpdate := .T.
   REFRESCA_DATOS(cArchivo)





   * SI EXISTE LISTA DE FICHEROS (ARRAY), CREAR SOLAPAS
   // desactivado en esta version de pruebas

   oFolder:SetOption(1)






ACTIVATE WINDOW oWnd VALID FIN( oActiveX) ;
   ON RESIZE ( oFolder:nWidth := oWnd:nWidth - 20 ,;
               oFolder:nHeight := oWnd:nHeight - 120 ,;
               oActiveX:nWidth := oFolder:aDialogs[1]:nWidth - 267 ,;
               oActiveX:nHeight := oFolder:aDialogs[1]:nHeight - 10 )

oFont:End()
oFont2:End()


RETURN(NIL)


//----------------------------------------------------------------------------
STATIC FUNCTION FIN(oActiveX)



oActiveX:End()
oActiveX:=nil



return .t.

//----------------------------------------------------------------------------
STATIC FUNCTION carga(cArchivo,oActiveX)

   IF FILE(cArchivo)
      REFRESCA_DATOS(cArchivo)
   ELSE
      cVar1:="Archivo no disponible."
      cVar2:="Fecha y hora no disponible"
      cVar3:="0 Kb"
      return(oActiveX)
   ENDIF

   oActiveX:Do( "LoadFile", cArchivo )
   oActiveX:Do( "SetCurrentPage", 1 )
   oActiveX:Do( "SetShowToolbar", .T. )

return(oActiveX)

//----------------------------------------------------------------------------

STATIC FUNCTION REFRESCA_DATOS(cArchivo)

   IF FILE(cArchivo)
      cVar1:=(LOWER(cArchivo))
      cVar2:=(DTOC(FDate(cArchivo))+"   "+FTime(cArchivo) )
      cVar3:=Calcula_Tamano(cArchivo)
   ELSE
      cVar1:="Archivo no disponible."
      cVar2:="Fecha y hora no disponible"
      cVar3:="0 Kb"
   ENDIF

   oGet1:Refresh()
   oGet2:Refresh()
   oGet3:Refresh()


RETURN(NIL)

//----------------------------------------------------------------------------

FUNCTION CALCULA_TAMANO(cArchivo)

LOCAL cTamano

IF FILE(cArchivo)
   IF FSIZE(cArchivo)<1048576
      cTamano:=ALLTRIM(STR(ROUND(FSIZE(cArchivo)/1024,0)))+" Kb"
   ELSE
      cTamano:=ALLTRIM(STR(ROUND(FSIZE(cArchivo)/(1024*1024),2)))+" Mb"
   ENDIF
ENDIF
RETURN(cTamano)
