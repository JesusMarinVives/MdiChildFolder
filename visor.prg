#include "Fivewin.ch"
#include "MdiChildFolder.ch"

FUNCTION VisorImagen(cFichero,oApp,oWndPrincipal)

LOCAL oWnd2
LOCAL oBar, aBtn[4]
local nZoom:=1, oImagen

   IF .NOT. FILE(cFichero) .OR. cFichero=NIL
      MsgAlert("Fichero inexistente o abierto por otro programa")
      RETURN(NIL)
   ENDIF

DEFINE WINDOW MDICHILDFOLDER oWnd2 OF oWndPrincipal TITLE "Visor Imagen"

   oBar := TBar():NewAt( 41+oWnd2:nTopFolderPosition, 0, 1440, 30,,, oWnd2, .F.,,,.F. )
   oBar:SetColor(CLR_BLACK,RGB(240,240,240))
   oBar:bRClicked := { | a,b | oWnd2:MenuFolders(,a+45,b) }   // cambia el menu de la TBAR por el menu de la App
   Botones_generales(oBar,oWndPrincipal,oApp)

   @0,160 BTNBMP aBtn[1] OF oBar FILE "VISOR_COMPLETO.BMP"   NOBORDER SIZE 34,34 TRANSPARENT ACTION nZoom:=ImagenAncho(oWnd2,oImagen)  TOOLTIP "Ajustar imagen al ancho de la ventana"
   @0,195 BTNBMP aBtn[2] OF oBar FILE "VISOR_PAGINA.BMP"     NOBORDER SIZE 34,34 TRANSPARENT ACTION nZoom:=CentraImagen(oWnd2,oImagen) TOOLTIP "Ajustar imagen al ancho y alto de la ventana"
   @0,230 BTNBMP aBtn[3] OF oBar FILE "VISOR_ZOOM_MAS.BMP"   NOBORDER SIZE 34,34 TRANSPARENT ACTION ( oImagen:Zoom(nZoom:=nZoom+0.25), oImagen:Refresh() ) TOOLTIP "Zoom +"
   @0,265 BTNBMP aBtn[4] OF oBar FILE "VISOR_ZOOM_MENOS.BMP" NOBORDER SIZE 34,34 TRANSPARENT ACTION ( oImagen:Zoom(nZoom:=nZoom-0.25), oImagen:Refresh() ) TOOLTIP "Zomm -"


   @76,5 IMAGE oImagen FILE cFichero SIZE 650,450 PIXEL OF oWnd2 SCROLL

   oImagen:LoadBMP( cFichero )



ACTIVATE WINDOW oWnd2 ;
   ON RESIZE oImagen:SetSize( oWnd2:nWidth-25, oWnd2:nHeight-120-oWnd2:nTopFolderPosition)

return(nil)

//----------------------------------------------------------------------------//

STATIC FUNCTION ImagenAncho(oWnd,oImagen)

LOCAL nAncho:=oWnd:nWidth -20
LOCAL nProporcionAncho:=0


oImagen:Zoom(1)
nProporcionAncho:=nAncho/oImagen:nWidth
oImagen:nWidth:=oImagen:nWidth*nProporcionAncho
oImagen:Zoom( nProporcionAncho)
oImagen:Refresh()

return(nProporcionAncho)



//----------------------------------------------------------------------------//

STATIC FUNCTION CentraImagen(oWnd,oImagen,lScroll)

LOCAL nAncho:=oWnd:nWidth -30
LOCAL nAlto:=oWnd:nHeight -120

LOCAL nProporcionAncho:=0
LOCAL nProporcionAlto:=0
DEFAULT lScroll:=.f.



oImagen:Zoom(1)

nProporcionAncho:=nAncho/oImagen:nWidth
nProporcionAlto:=nAlto/(oImagen:nHeight)

oImagen:nWidth:=oImagen:nWidth*nProporcionAncho
oImagen:nHeight:=oImagen:nHeight*nProporcionAlto



IF nProporcionAncho>nProporcionAlto
   oImagen:Zoom( nProporcionAlto)
ELSE
   oImagen:Zoom( nProporcionAncho)
ENDIF


oImagen:Refresh()
IF lScroll=.t.
   oImagen:ScrollAdjust()
ENDIF

IF nProporcionAncho>nProporcionAlto
   Return( nProporcionAlto)
ELSE
   Return( nProporcionAncho)
ENDIF

oImagen:Refresh()

return(nil)
