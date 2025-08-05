//  MdiChildFolder - New() - Página en blanco. Para que sirva de plantilla
//  MdiChildFolder - New2() - Página en blanco, con un RibbonBar superior. Pedido por Leandro
//  MdiChildFolder - New3() - Pagina con un folde ajustado al tamaño de la ventana

#include "Fivewin.ch"
#include "MdiChildFolder.ch"

//------------------------------------------------------------------------------

FUNCTION New(oApp,oWndPrincipal)

LOCAL oWnd

   DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Nueva"

   ACTIVATE WINDOW oWnd


RETURN(NIL)


//------------------------------------------------------------------------------

FUNCTION New2(oApp,oWndPrincipal)

LOCAL oWnd


   DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Ribbon"

      oWnd:nTopFolderPosition:= 140

      Crea_Ribbon2(oWnd,oWndPrincipal,oApp)

   ACTIVATE WINDOW oWnd

RETURN(NIL)

//-----------------------------------------------------------------------------

// New3 - Ventana con un folder y probando ::SetControl
// Está ajustado como si tuvieramos una barra de botones
// Se puede cambiar en el METHOD RESIZE

FUNCTION New3(oApp,oWndPrincipal)

LOCAL oWnd
LOCAL oFolder


   DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Folder"

    @100,1 FOLDER oFolder OF oWnd PROMPT "Folder 1","Folder 2", "Folder ..... n" PIXEL SIZE 100,100

    oWnd:SetControl(oFolder)

   ACTIVATE WINDOW oWnd


RETURN(NIL)
