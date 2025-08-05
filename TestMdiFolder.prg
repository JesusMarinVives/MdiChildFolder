#include "Fivewin.ch"
#include "metro.ch"


STATIC oWnd
STATIC oApp




function Main()

Local aCoors := GetCoors( FindWindow("Shell_TrayWnd","") )

   oApp:=TApplication()
   errorsys()
   SetHandleCount(200)
   SET DATE TO ITALIAN
   SET CENTURY ON
   SET EPOCH TO 2000
   SET DECIMALS TO 2
   SET DATE FORMAT "dd/mm/yyyy"


   DEFINE WINDOW oWnd PIXEL MDI STYLE nOR( WS_POPUP, WS_BORDER ) COLOR CLR_BLACK, RGB(240,240,240) FROM 0,0 TO aCoors[1], aCoors[4]-1

   IF VALTYPE(oWnd:oMenu)="O"
      oWnd:oMenu:End()
      oWnd:oMenu:=NIL
   ENDIF

   ACTIVATE WINDOW oWnd ON INIT ( Quita_menu(oWnd), My_maximized(oWnd), Menu(oWnd,oApp) )

RETURN(NIL)

//-----------------------------------------------------------------------------
// ESTA FUNCION MAXIMIZA LA VENTANA PERO TENIENDO EN CUENTA DONDE ESTA LA BARRA DE WINDOWS
FUNCTION My_maximized(oWnd)

Local aCoors := GetCoors( FindWindow("Shell_TrayWnd","") )

   oWnd:Move(0,0,aCoors[4],aCoors[1],.t.)

RETURN(NIL)

//-----------------------------------------------------------------------------
// Eliminamos el menu de la ventana MDI
FUNCTION Quita_menu(oWnd)

   IF VALTYPE(oWnd:oMenu)="O"
      oWnd:oMenu:End()
      oWnd:oMenu:=NIL
      oWnd:Refresh()
   ENDIF

return(nil)



//---------------------------------------------------------------------------//

CLASS TApplication


    DATA cLogo       INIT "LOGO.BMP"
    DATA cSistema    INIT "MdiFolder 2"
    DATA cPublicidad INIT "Entorno Mdi Child en folders"
    DATA cCopy       INIT "Jesus Marin Vives"
ENDCLASS



//----------------------------------------------------------------------------
/*
FUNCTION GetNewMdiAlias(cAlias)

LOCAL nVentana := 0
LOCAL i := 1
LOCAL nPosA:=0, nPosB:=0
LOCAL cUltimoEncontrado := ""

LOCAL cDevolver:=""

FOR i=1 TO LEN( oWnd:oWndClient:aWnd )
      IF oWnd:oWndClient:aWnd[i]:cCaption = cAlias    // SOLO = , para que encuentre clientes pero no clientes [ ]
         ++nVentana
         cUltimoEncontrado = oWnd:oWndClient:aWnd[i]:cCaption
      ENDIF
NEXT i

IF nVentana = 0   // no ha encontrado ninguno
   RETURN( UPPER(cAlias+"1") )
ELSE
   IF AT("[",cUltimoEncontrado) = 0
      ++nVentana
      RETURN( UPPER(cAlias+ALLTRIM(STR(nVentana)))  )
   ELSE
      nPosA := AT("[",cUltimoEncontrado)
      nPosB := AT("]",cUltimoEncontrado)
      nVentana:= VAL( SUBSTR( cUltimoEncontrado, nPosA+1, nPosB-(nPosA+1) ) )+1
      RETURN( UPPER(cAlias+ALLTRIM(STR(nVentana))) )
   ENDIF
ENDIF

RETURN( cAlias )

 */
