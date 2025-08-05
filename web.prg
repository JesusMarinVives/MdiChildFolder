#include "Fivewin.ch"
#include "MdiChildFolder.ch"

FUNCTION OpcionWeb(oWndPrincipal,oApp)

LOCAL oWnd
LOCAL oBar
LOCAL oWebView

DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Navegador web"

   oBar := TBar():NewAt( 41+oWnd:nTopFolderPosition, 0, 1440, 30,,, oWnd, .F.,,,.F. )
   oBar:SetColor(CLR_BLACK,RGB(240,240,240))
   oBar:bRClicked := { | a,b | oWnd:MenuFolders(,a+40,b) }   // cambia el menu de la TBAR por el menu de la App
   Botones_generales(oBar,oWndPrincipal,oApp)

ACTIVATE WINDOW oWnd ON INIT oWebView:=Web2(oWnd,oWebView) ;
   ON RESIZE oWebView:SetSize( oWnd:nWidth-45, oWnd:nHeight-165-oWnd:nTopFolderPosition)

return(nil)
//----------------------------------------------------------------------------//

STATIC FUNCTION Web2(oWnd,oWebView)

LOCAL oWndX

DEFINE WINDOW oWndX PIXEL FROM 75+oWnd:nTopFolderPosition,5 TO 300,1200 OF oWnd STYLE nOr( WS_VISIBLE, WS_BORDER )

   oWebView = TWebView():New(, oWndx:hWnd )
   oWebView:Navigate( "http://www.google.com" )
   oWebView:SetUserAgent( "Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/103.0.5060.53 Mobile Safari/537.36" )

ACTIVATE WINDOW oWndX

return( oWebView )
