#include "FiveWin.ch"
#include "Constant.ch"
#include "MdiChildFolder.ch"

#define WM_MDICREATE        544   // 0x0220
#define WM_MDIDESTROY       545   // 0x0221
#define WM_MDIACTIVATE      546   // 0x0222
#define WM_MDIRESTORE       547   // 0x0223
#define WM_MDINEXT          548   // 0x0224
#define WM_MDIMAXIMIZE      549   // 0x0225
#define WM_MDITILE          550   // 0x0226
#define WM_MDICASCADE       551   // 0x0227
#define WM_MDIICONARRANGE   552   // 0x0228
#define WM_MDIGETACTIVE     553   // 0x0229
#define WM_MDISETMENU       560   // 0x0230
#define WM_CHILDACTIVATE     34   // 0x22
#define WM_GETFONT           49   // 0x0031
#define WM_NCACTIVATE       134   // 0x0086
#define WM_SETICON          128   // 0x0080
#define WM_SYSCOMMAND       274   // 0x0112

#define SC_RESTORE        61728
#define SC_CLOSE          61536   // 0xF060
#define SC_MINIMIZE       61472
#define SC_NEXT           61504
#define SC_MAXIMIZE       61488   // 0xF030

#define IDC_ARROW         32512

#define CW_USEDEFAULT     32768

#define BAR_TOP         1
#define BAR_LEFT        2
#define BAR_RIGHT       3
#define BAR_DOWN        4
#define BAR_FLOAT       5

#define CS_DBLCLKS      8

#ifdef __XPP__
   #define ::Super ::TWindow
#endif

#define TME_LEAVE    2
#define SW_NORMAL              1
#define SW_MAXIMIZE            3
#define SW_MINIMIZE            6
#define SW_RESTORE             9

#define GW_HWNDNEXT        2
#define GW_CHILD           5

STATIC nRowPos, nColPos, lDrag := .F., lRResize := .F., lBResize := .F.  // VARIABLES PARA MOVER LA VENTANA, RESIZE, ETC...
STATIC nMdiPos    := 1                 // primer elemento a mostrar cuando hay mas botones que espacio visible
STATIC oVentanaFrame

//----------------------------------------------------------------------------//

CLASS TMdiChildFolder FROM TWindow

   DATA   oWndClient, oControl
   DATA   lKeepMenu
   DATA   nMenuInfo
   DATA   bPostEnd

   DATA   oBarFolder                 // es la barra falsa, una imagen, donde van los folders
   DATA   oButtonClose               // boton x  cerrar aplicacion
   DATA   oButtonMaxi                // boton Maximizar la ventana
   DATA   oButtonRestore             // boton Restaura tamaño
   DATA   oButtonMinimize            // boton minimizar aplicacion
   DATA   oBarMdiBts                 // falso fondo gris, donde van los 4 botones anteriores. Esto evita el redondeo de los botones
   DATA   nTopFolderPosition        INIT 0     // POSICION INDIVIDUAL DE nTop PARA LOS FOLDERS
   DATA   nTopGlobalFolderPosition  INIT 0     // IDEM POSICION GLOBAL. DEFINIR EN LA PRIMERA MDICHILDFOLDER
   DATA   cDirExe                   INIT  cFILEPATH( GETMODULEFILENAME( GETINSTANCE() ) )   //ruta completa donde se ejectua el exe terminado en /
   DATA   nOldTop       INIT 100     // posicion y medidas para cuando se restaura el tamaño
   DATA   nOldLeft      INIT 100
   DATA   nOldWidth     INIT 600
   DATA   nOldHeight    INIT 400
   DATA   aBotonesFolder INIT {}     // array de los botones/folder que tiene esta ventana

   DATA bRClick


   DATA LCHILDAUTOSIZE INIT .T.





   CLASSDATA lRegistered AS LOGICAL

   METHOD New( nTop, nLeft, nBottom, nRight, cTitle, nStyle, oMenu,;
               oWnd, oIcon, lVScroll, nClrText, nClrBack, oCursor,;
               oBrush, lPixel, lHScroll, nHelpId, cBorder, lSysMenu,;
               lCaption, lMin, lMax, nMenuInfo  ) CONSTRUCTOR

   METHOD Maximize() INLINE ::oWndClient:ChildMaximize( Self )

   METHOD MdiActivate( lOn, hWndAct, hWndDeAct )

   METHOD Restore()  INLINE ::oWndClient:ChildRestore( Self )

   METHOD Activate( cShow, bLClicked, bRClicked, bMoved, bResized, bPainted,;
                    bKeyDown, bInit, bUp, bDown, bPgUp, bPgDn,;
                    bLeft, bRight, bPgLeft, bPgRight, bValid )

   METHOD End()

   METHOD Center() INLINE WndCenter( ::hWnd, ::oWndClient:hWnd )

   METHOD Copy() INLINE If( ::oControl != nil, ::oControl:Copy(), )
   METHOD Cut()  INLINE If( ::oControl != nil, ::oControl:Cut(), )

   METHOD Delete() INLINE ;
               If( ::oControl != nil, ::oControl:Delete(), )

   METHOD Paste( cText ) INLINE ;
               If( ::oControl != nil, ::oControl:Paste( cText ), )

   METHOD Find( cText ) INLINE ;
               If( ::oControl != nil, ::oControl:Find( cText ), )

   METHOD FindNext() INLINE ;
               If( ::oControl != nil, ::oControl:FindNext(), )

   METHOD Print( oTarget, nRow, nCol, nScale )

   METHOD GotFocus() INLINE ::Super:GotFocus(),;
                            ::oWnd:oWndActive := Self

   METHOD HandleEvent( nMsg, nWParam, nLParam )

   METHOD Next() INLINE ::oWndClient:ChildNext( Self )
   METHOD Prev() INLINE ::oWndClient:ChildNext( Self, .t. )

   METHOD KeyDown( nKey, nFlags )
   METHOD KeyChar( nKey, nFlags )

   METHOD Properties() INLINE ;
               If( ::oControl != nil, ::oControl:Properties(), )

   METHOD Replace() INLINE ;
               If( ::oControl != nil, ::oControl:Replace(), )

   METHOD SelectAll() INLINE ;
               If( ::oControl != nil, ::oControl:SelectAll(), )

   METHOD SetControl( oCtrl ) INLINE ;
          ::oClient := ::oControl := oCtrl, ::ReSize()

   METHOD SetMenu( oMenu, nMenuInfo ) INLINE ::oMenu := oMenu,;
             ::oWnd:SetMenu( oMenu, ::nMenuInfo := nMenuInfo )

   METHOD SetFocus() INLINE ::oWnd:oWndClient:ChildActivate( Self )

   METHOD ReDo() INLINE ;
               If( ::oControl != nil, ::oControl:ReDo(), )

   METHOD UnDo() INLINE ;
               If( ::oControl != nil, ::oControl:UnDo(), )

   METHOD IsZoomed() INLINE IsZoomed( ::hWnd )
   METHOD IsIconic() INLINE IsIconic( ::hWnd )

   METHOD SetSize( nWidth, nHeight ) INLINE ; // to properly resize contained dialogs
          ( ::Hide(), ::Super:SetSize( nWidth, nHeight, .t. ), ::Show() )

   // METHOD Command( nWParam, nLParam ) INLINE LogFile( "mdichild.txt", { nWParam, nLParam } )

   // JESUS MARIN VIVES
   // METODOS PARA TmdiChildFolder

   METHOD Botones_Mdi()          // crea los botones cerrar, minimizar, maximizar....
   METHOD Ajusta_botones_mdi()   // ajusta los botones cerrar,.... a su posicion correcta dentro de la ventana
   METHOD Movimientos_ventana()  // define como se comporta la ventana en cuanto a sus movimientos
   METHOD Cambia_mdiframe()      // cambia la ventana de maximizada a restaurada
   METHOD Se_ha_movido()         // Actualiza coordenadas cuando se mueve la ventana
   METHOD Ha_cambiado()          // Actualiza coordenadas cuando cambia el tamaño la ventana
   METHOD Paint()                // Crea, refresca o borra las solapas. Despues llama a Super:Paint()
   METHOD Genera_botones_mdi()   // Genera una lista de la ventanas MDI CHILD
   METHOD Borra_boton_todas()    // borra un boton en todas las ventanas
  * METHOD Crea_Boton_Todas()     // Crea un boton en todas las ventanas
   METHOD GetNewMdiCaption()     // Devuelve el nombre de la ventana. Si está duplicado +numero
   METHOD Mover_ventanas_no_visibles() // Mueve las solapas de izq a der
   METHOD MenuFolders()          // Despliega un menu de ventanas
   METHOD GoToMenu()             // Se desplaza y activa la ventana 1  (normalmente un menu principal)
   METHOD RESIZE()                // REESCRIBIMOS ESTA FUNCION PARA ACOPLAR A MdiFolder el SetControl()
   METHOD Crea_Folders()          // Crea los folders en la nueva ventana

ENDCLASS

//----------------------------------------------------------------------------//

METHOD New( nTop, nLeft, nBottom, nRight, cTitle, nStyle, oMenu, oWnd,;
            oIcon, lVScroll, nClrFore, nClrBack, oCursor, oBrush,;
            lPixel, lHScroll, nHelpId, cBorder, lSysMenu, lCaption,;
            lMin, lMax, nMenuInfo, lUnicode ) CLASS TMdiChildFolder

   local lMaximize   := .f.

   DEFAULT cTitle   := "MDI Child Folder " + AllTrim( Str( Len( oWnd:oWndClient:aWnd ) + 1 ) ),;
           lVScroll := .f., lHScroll := .f.,;
           oWnd     := GetWndFrame(),;
           nClrFore := oWnd:oWndClient:nClrText,;
           nClrBack := oWnd:oWndClient:nClrPane,;
           nStyle   := 0,;
           cBorder  := "SINGLE", lSysMenu := .t., lCaption := .t.,;
           lMin     := .t., lMax := .t., lPixel := .f., ;
           lUnicode := FW_SetUnicode()


   ::lUnicode := lUnicode
   if oWnd:lChildAutoSize .and. ;
      If( Empty( oWnd:oWndClient:aWnd ), IsZoomed( oWnd:hWnd ), IsZoomed( oWnd:oWndClient:GetActive():hWnd ) )
      lMaximize   := .t.
   endif

   if nStyle == 0
      nStyle = nOr( WS_CLIPCHILDREN, WS_VISIBLE, ;
                    If( cBorder == "NONE",   0, 0 ),;
                    If( cBorder == "SINGLE", WS_THICKFRAME, 0 ),;
                    If( lCaption, WS_CAPTION, 0 ),;
                    If( lSysMenu .and. lCaption, WS_SYSMENU, 0 ),;
                    If( lMin .and. lCaption, WS_MINIMIZEBOX, 0 ),;
                    If( lMax .and. lCaption, WS_MAXIMIZEBOX, 0 ),;
                    If( lVScroll, WS_VSCROLL, 0 ),;
                    If( lHScroll, WS_HSCROLL, 0 ),;
                    If( lMaximize, WS_MAXIMIZE, 0 ) )
   endif

   // para evitar el parpadeo al abrir la ventana. De esta manera no muestra la barra azul de la ventana
   ::nTop       = -400
   ::nLeft      = -400
   ::nBottom    = -200
   ::nRight     = -200
   // fin nota



   ::oWndClient = oWnd:oWndClient
   ::oWnd       = oWnd
   ::nStyle     = nStyle
   ::oIcon      = oIcon
   ::lVisible   = .t.
   ::aControls  = {}
   ::nHelpId    = nHelpId
   ::cCaption   = ::GetNewMdiCaption( cTitle )   // OBTIENE NUEVO NOMBRE, SI EXISTE ENTONCES NUMERADO [n]
   ::lKeepMenu  = .f.
   ::nMenuInfo  = nMenuInfo
   ::oCursor    = oCursor
   ::SetColor( nClrFore, nClrBack, oBrush )

   #ifndef __CLIPPER__
      DEFAULT ::lRegistered := .f.  // Harbour and XPP keeps failing here
   #endif

   if ! ::lRegistered
      if FW_SetUnicode()
         ::lRegistered = RegisterClassW( "TMDICHILD",;
                                     nOR( CS_VREDRAW, CS_HREDRAW, CS_DBLCLKS ),;
                                     0, 0, 0, 0, 0, "", GetMDIChlProc() )
      else
         ::lRegistered = RegisterClass( "TMDICHILD",;
                                     nOR( CS_VREDRAW, CS_HREDRAW, CS_DBLCLKS ),;
                                     0, 0, 0, 0, 0, "", GetMDIChlProc() )
      endif
   endif

   // ESTE CREATE ES DISTINTO
   ::hWnd = CreateMdiWindow( "TMDICHILD", cTitle, ::nStyle, ::nTop, ::nLeft, ::nBottom, ::nRight,;
                             ::oWndClient:hWnd, GetInstance() )

   ::Link()
   SetInitItemsChilds()

   if oMenu != nil
      oMenu:lMenuBar := .T.
      ::SetMenu( oMenu, nMenuInfo )
   endif

   if lVScroll
      DEFINE SCROLLBAR ::oVScroll VERTICAL OF Self
   endif
   if lHScroll
      DEFINE SCROLLBAR ::oHScroll HORIZONTAL OF Self
   endif

   ::GetFont()

   ::oWndClient:Add( Self )

   SetWndDefault( Self )              // Set Default DEFINEd Window
   ::oWnd:oWndActive = Self

   if oIcon != nil
      ::SendMsg( WM_SETICON, 0, oIcon:hIcon )
   endif

   ::SendMsg( WM_NCACTIVATE, 1 ) // Thanks to EMG



return Self

//----------------------------------------------------------------------------//

METHOD Activate( cShow, bLClicked, bRClicked, bMoved, bResized, bPainted,;
                 bKeyDown, bInit, bUp, bDown, bPgUp, bPgDn, bLeft, bRight,;
                 bPgLeft, bPgRight, bValid ) CLASS TMdiChildFolder

   if cShow == nil .and. ::oWnd:lChildAutoSize .and. lAnd( ::nStyle, WS_MAXIMIZE )
      cShow    := "MAXIMIZED"
   endif

   ::oWndClient:ChildActivate( Self )

   ::Super:Activate( cShow, bLClicked, bRClicked, bMoved, bResized, bPainted,;
                   bKeyDown, bInit, bUp, bDown, bPgUp, bPgDn, bLeft, bRight,;
                   bPgLeft, bPgRight, bValid )

   ::lVisible := .t.

   If ::oControl != nil
      ::oControl:SetFocus()
   Endif

   // MdiChildFolder
   // Jesús Marín Vives - Mayo ////////////////////////////////////////////
   // Revisado 01/08/2025
   // Comprobando que la ventana principal sea POPUP con BORDER
   IF ::oWnd:nStyle <> -2139095040
      ::Hide()
      ::oWnd:Hide()
      MsgStop("Error de tipo de ventana contenedora."+CRLF+"La ventana MDI FRAME debería ser"+CRLF+"nOR( WS_POPUP, WS_BORDER ) ","Aviso de error grave. CLASS MdiChildFolder" )
      ::oWnd:Destroy()
   ENDIF
   // Eliminamos el menu MDI de la ventana principal.
   IF VALTYPE(::oWnd:oMenu)="O"
      ::oWnd:oMenu:End()
      ::oWnd:oMenu:=NIL
   ENDIF
   // Asignamos a una variable statica el frame
   oVentanaFrame := ::oWnd
   // Asignamos un color a la ventana
   ::SetColor(CLR_BLACK, RGB(240,240,240))
   // Maximizamos la ventana
   ::Maximize()

   // Creando la barra de los folders
   IF ::nTopGlobalFolderPosition <> 0
      ::nTopFolderPosition := ::nTopGlobalFolderPosition
   ENDIF

   // aqui podemos comprobar si existe el fichero bmp antes de continuar
   // Se podría cambiar por imagenes guardadas como código. Ver source\function\bitmaps.c
   @::nTopFolderPosition,0 IMAGE ::oBarFolder FILE ::cDirExe+"FONDO_GRIS.jpg" SIZE 2000,39 OF Self PIXEL NOBORDER   // meter esta imagen en una dll
   @::nTopFolderPosition, ::nWidth-16-135 IMAGE ::oBarMdiBts FILE ::cDirExe+"FONDO_GRIS.jpg" SIZE 135,39 OF Self PIXEL NOBORDER   // meter esta imagen en una dll


   // Botones MDI  -> crea los botones, los ajusta y define movimientos ventana
   ::Botones_mdi()

   // Forzamos un paint()
   ::Paint()

   // Menu general ventanas MDI
   ::bRClicked := { |a,b| ::menufolders(,a,b) }

   // Creamos todos los botones de esta ventana
   ::Crea_Folders()



return nil

//----------------------------------------------------------------------------//

METHOD End() CLASS TMdiChildFolder

   local lEnd  := .f.
   local hCtrlNext

   if ::bValid == nil .or. Eval( ::bValid )
      if ::oMenu != nil .and. ! ::lKeepMenu
         ::oMenu:End()
      endif
      ::oWndClient:ChildClose( Self )
      if ValType( ::bPostEnd ) == 'B'
         Eval( ::bPostEnd )
      endif
      lEnd     := .t.

      // fuerzo un paint para que me refresque resto de botones mdifolder
      ::Borra_boton_todas()
      ::paint()

   endif

return lEnd

//----------------------------------------------------------------------------//

METHOD KeyDown( nKey, nFlags ) CLASS TMdiChildFolder

   // There is no a standard behavior for WM_KEYDOWN messages so we have
   // to process them !

   if nKey == VK_F4 .and. GetKeyState( VK_CONTROL )
      ::SendMsg( WM_SYSCOMMAND, SC_CLOSE )
      return 0
   endif

   if nKey == VK_F6 .and. GetKeyState( VK_CONTROL )
      ::SendMsg( WM_SYSCOMMAND, SC_NEXT )
      return 0
   endif

return ::Super:KeyDown( nKey, nFlags )

//----------------------------------------------------------------------------//

METHOD KeyChar( nKey, nFlags ) CLASS TMdiChildFolder

   if nKey == VK_ESCAPE
      *::End()     // evitamos que al pulsar ESC cierre una ventana
      return 0
   endif

return ::Super:KeyChar( nKey, nFlags )

//----------------------------------------------------------------------------//

METHOD HandleEvent( nMsg, nWParam, nLParam ) CLASS TMdiChildFolder

   #ifdef __CLIPPER__
      if nMsg == WM_MDIACTIVATE
         return ::MdiActivate( nWParam == 1, nLoWord( nLParam ),;
                               nHiWord( nLParam ) )
      endif
   #else
      if nMsg == WM_MDIACTIVATE
         return ::MdiActivate( ::hWnd == nLParam, nLParam, nWParam )
      endif
   #endif

return ::Super:HandleEvent( nMsg, nWParam, nLParam )

//----------------------------------------------------------------------------//

METHOD MdiActivate( lOn, hWndAct, hWndDeAct ) CLASS TMdiChildFolder

   if lOn
      if ::oMenu != nil
         ::oWnd:SetMenu( ::oMenu, ::nMenuInfo )
      endif
   else
      if ::oMenu != nil
         ::oWnd:SetMenu( ::oWnd:oMenuStart )
      endif
   endif

return nil

//----------------------------------------------------------------------------//

METHOD Print( oTarget, nRow, nCol, nScale ) CLASS TMdiChildFolder

   if ::bPrint != nil
      Eval( ::bPrint, Self )
      return nil
   endif

   if ::oControl != nil
      ::oControl:Print( oTarget, nRow, nCol, nScale )
   else
      ::Super:Print( oTarget, nRow, nCol, nScale )
   endif

return nil

//----------------------------------------------------------------------------//
// JESÚS MARÍN VIVES
// METODOS PARA LA CLASE TmdiChildFolder
//----------------------------------------------------------------------------//

METHOD Botones_mdi() CLASS TMdiChildFolder


LOCAL nAncho := ::nWidth-16
Local aCoors := GetCoors( FindWindow("Shell_TrayWnd","") )



   @-2,90 BTNBMP ::oButtonClose FILE ::cDirExe+"W11_MDI_CLOSE.bmp" SIZE 45,44 OF ::oBarMdiBts NOBORDER 2007 FLAT

      ::oButtonClose:cToolTip=CRLF+"   Cerrar aplicación   "+CRLF+" "
      ::oButtonClose:bAction := { || ( ::oWnd:End() ) }
      ::oButtonClose:bClrGrad := { | lInvert | If( lInvert, ;
               { { 1/3, nRGB( 196,43,28), nRGB(196,43,28  ) }, ;    // al pasar . ROJO
                 { 2/3, nRGB( 196,43,28), nRGB(196,43,28 ) }  ;
               }, ;
               { { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }, ;    // color del boton
                 { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }  ;
               } ) }


   @-2,45 BTNBMP ::oButtonRestore FILE ::cDirExe+"W11_MDI_RESTAURAR.bmp" SIZE 46,44 OF ::oBarMdiBts NOBORDER 2007 FLAT

      ::oButtonRestore:cToolTip=CRLF+"   Restaurar tamaño   "+CRLF+" "
      ::oButtonRestore:bAction := { || ( ::oWnd:Move( ::nOldTop, ::nOldLeft, ::nOldWidth, ::nOldHeight,.t. ), ::Ajusta_botones_mdi() ) }
      ::oButtonRestore:bClrGrad := { | lInvert | If( lInvert, ;
               { { 1/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }, ;    // al pasar . gris
                 { 2/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }  ;
               }, ;
               { { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }, ;    // color del boton
                 { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }  ;
               } ) }


   @-2,45 BTNBMP ::oButtonMaxi FILE ::cDirExe+"W11_MDI_MAXIMIZAR.bmp" SIZE 46,44 OF ::oBarMdiBts NOBORDER 2007 FLAT

      ::oButtonMaxi:cToolTip=CRLF+"   Maximizar tamaño   "+CRLF+" "
      ::oButtonMaxi:bAction := { || ( ::oWnd:Move(0,0,aCoors[4],aCoors[1],.t.), ::Ajusta_Botones_mdi() ) }
      ::oButtonMaxi:bClrGrad := { | lInvert | If( lInvert, ;
               { { 1/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }, ;    // al pasar . gris
                 { 2/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }  ;
               }, ;
               { { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }, ;    // color del boton
                 { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }  ;
               } ) }

   @-2,0 BTNBMP ::oButtonMinimize FILE ::cDirExe+"W11_MDI_MINIMIZAR.bmp" SIZE 46,44 OF ::oBarMdiBts NOBORDER 2007 FLAT

      ::oButtonMinimize:cToolTip=CRLF+"   Minimizar   "+CRLF+" "
      ::oButtonMinimize:bAction := { || ShowWindow( ::oWnd:hWnd, SW_MINIMIZE )  }
      ::oButtonMinimize:bClrGrad := { | lInvert | If( lInvert, ;
               { { 1/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }, ;    // al pasar . gris
                 { 2/3, nRGB( 228,228,228 ), nRGB( 228,228,228 ) }  ;
               }, ;
               { { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }, ;    // color del boton
                 { 1/2, nRGB( 218,218,218), nRGB(218,218,218 ) }  ;
               } ) }


      // defino MOVIMIENTO DE LA VENTANA
      ::Movimientos_ventana()



return(nil)
//---------------------------------------------------------------------------//

METHOD Ajusta_botones_mdi() CLASS TMdiChildFolder


LOCAL nAncho := ::nWidth-16
Local aCoors := GetCoors( FindWindow("Shell_TrayWnd","") )       // lo gastare luego

IF VALTYPE( ::oBarFolder )<>"O"
   msgalert("No existe ::oBarFolder ")
ENDIF


::oBarFolder:nWidth := nAncho -135     // ajusta el tamaño del bar folder

// RECOLOCO oBarMdiBts.. la barra gris donde van los 4 botones MDI
::oBarMdiBts:nLeft = nAncho - 135

// muestro los botones maximizar o restaurar dependiendo del tamaño de la ventana

IF ::oWnd:nTop = 0 .AND. ::oWnd:nLeft = 0 .AND. ::oWnd:nWidth = aCoors[4] .AND. ::oWnd:nHeight = aCoors[1] // esta maximizado
   ::oButtonMaxi:Hide()
   ::oButtonRestore:Show()
ELSE
   ::oButtonMaxi:Show()
   ::oButtonRestore:Hide()
ENDIF

RETURN(NIL)

//----------------------------------------------------------------------------//

METHOD MOVIMIENTOS_VENTANA() CLASS TMdiChildFolder



::oBarFolder:bLDblClick := { || ( ::Cambia_mdiframe(), ::Paint() ) }       // EVAL(::bPainted)


::oBarFolder:bLClicked := { | nRow, nCol | If( nRow < 25, ( CursorDrag(), ::Capture(), nRowPos := nRow, nColPos := nCol, lDrag := .T. ),) }



::bLClicked = { | nRow, nCol | If( nRow > 25 .and. nRow < ::nHeight-50 .and. nCol > ::nWidth - 50 .and. nCol < ::nWidth + 50, ( CursorWE(), LockWindowUpdate( ::oWnd:hWnd ), ::Capture(), nRowPos := nRow, nColPos := nCol, lRResize := .T. ),) ,;
                               If( nRow > 25 .and. nRow < ::nHeight    .and. nRow > ::nHeight- 80, ( CursorNS(), LockWindowUpdate( ::oWnd:hWnd ), ::Capture(), nRowPos := nRow, nColPos := nCol, lBResize := .t. ),) }


::bMMoved = { | nRow, nCol | TrackMouseEvent( ::hWnd, TME_LEAVE ),;
                               If( nRow > 25 .and. nRow < ::nHeight-50 .and. nCol > ::nWidth - 30 .and. nCol < ::nWidth + 50,  CursorWE(), ),;
                               If( nRow > 25 .and. nRow < ::nHeight    .and. nRow > ::nHeight- 50, CursorNS(), ) ,;
                               If( lDrag .and. IsOverWnd( ::oWnd:hWnd, nRow, nCol ) ,;
                                   ( ::oWnd:Move( ::oWnd:nTop - ::nTopFolderPosition + nRow - nRowPos, ::oWnd:nLeft + nCol - nColPos,,, .T. ), ::Se_ha_movido() ), ),;
                               If( lRResize   ,; //.and. IsOverWnd( oVentanaPrincipal:hWnd, nRow, nCol ) ,;
                                   ( CursorWE(),;
                                     ::oWnd:SetSize( ::oWnd:nWidth + nCol - nColPos, ::oWnd:nHeight, .f. ),;
                                     nColPos := nCol, nRowPos := nRow, ::Ha_cambiado() ), ) ,;
                               If( lBResize ,; //.and. IsOverWnd( oVentanaPrincipal:hWnd, nRow, nCol ) ,;
                                   ( CursorNS(),;
                                     ::oWnd:SetSize( ::oWnd:nWidth, ::oWnd:nHeight + nRow - nRowPos, .t. ),;
                                     nColPos := nCol, nRowPos := nRow, ::Ha_cambiado() ), ) }

::bLButtonUp = { | nRow, nCol | CursorArrow(),;
                                 ::oWnd:SetSize( ::oWnd:nWidth, ::oWnd:nHeight, .t. ),;
                                 ReleaseCapture(), lDrag := .F., lRResize := .F., lBResize := .F.,;
                                 LockWindowUpdate(), ::Refresh() }


return(nil)




//--------------------------------------------------------------------------
//  CAMBIA LA VENTANA PRINCIPAL DE MAXIMIZADA A CENTRADA
METHOD Cambia_mdiframe() CLASS TMdiChildFolder

Local aCoors := GetCoors( FindWindow("Shell_TrayWnd","") )
Local i := 1

IF ::oWnd:nTop = 0 .AND. ::oWnd:nLeft = 0 .AND. ::oWnd:nWidth = aCoors[4] .AND. ::oWnd:nHeight = aCoors[1]   //  MAXIMIZADA
  ::oWnd:Move( ::nOldTop, ::nOldLeft, ::nOldWidth, ::nOldHeight,.t. )
ELSE
   ::oWnd:Move( 0,0, aCoors[4], aCoors[1], .t. )
ENDIF

UpdateWindow( ::oWnd:hWnd )
::Ajusta_botones_mdi()

RETURN(NIL)

//----------------------------------------------------------------------------//
METHOD Se_ha_movido() CLASS TMdiChildFolder   // cambia la posicion

::nOldTop    := ::oWnd:nTop
::nOldLeft   := ::oWnd:nLeft
::nOldWidth  := ::oWnd:nWidth
::nOldHeight := ::oWnd:nHeight

LockWindowUpdate( ::oWnd:hWnd )        // para que cuando las coordenas aumentan (hacia la derecha y hacia abajo, funcione el Drag)
::Ajusta_botones_mdi()

RETURN(NIL)

//----------------------------------------------------------------------------//

METHOD Ha_cambiado() CLASS TMdiChildFolder     // cambia el tamaño

::nOldTop    := ::oWnd:nTop
::nOldLeft   := ::oWnd:nLeft
::nOldWidth  := ::oWnd:nWidth
::nOldHeight := ::oWnd:nHeight

LockWindowUpdate( ::oWnd:hWnd )        // para que cuando las coordenas aumentan (hacia la derecha y hacia abajo, funcione el Drag)
::Ajusta_botones_mdi()

return(nil)


//----------------------------------------------------------------------------//

METHOD Paint() CLASS TMdiChildFolder

local i:=0, iZ:=0, ii:=0
local acCaptions:={}
local aCaptionButtons := {}   // lista de los caption de los botones existentes
local nPos:=10
local lEncontrado:=.f.
LOCAL X:=0, z:=0
LOCAL oFont
LOCAL nCaso:=3   // antes 0
LOCAL nDelete:=0
LOCAL MiniButton
LOCAL nBtnWidth  := 119      // DE MOMENTO NO CAMBIAR EL ANCHO DE LOS FOLDERS PUES VA CON UNA IMAGEN
LOCAL nBtnHeight := 28       // IDEM
LOCAL oIcono1, oIcono2
LOCAL N:=0, aVentanas:={}        // para el blucle de creacion en todas las ventanas





SysRefresh()
if ::bPainted<>nil
   EVAL(::bPainted)
endif

// revisar que existe como array aControls de una imagen (que es la nueva barra)
// revisamos que existe la barra de solapas, pq cuando inicia todavia no existe como objeto
if ::oBarFolder:ClassName() = "NIL"
   return(nil)
endif
if ::oBarFolder:ClassName() <> "TBAR"
   IF VALTYPE(::oBarFolder:aControls)="U"    // PARECE SER QUE AL CREAR UNA IMAGEN, NO SE DEFINE aControls
      ::oBarFolder:aControls := {}
   ENDIF
endif



acCaptions:=::genera_botones_mdi()         // GENERA UNA LISTA DE LAS VENTANAS EXISTENTES
// creamos el array con el caption de los botones que ya tenemos, por si necesitamos borrarlos
aCaptionButtons:={}

for i=1 to len(::oBarFolder:aControls)
   aadd(aCaptionButtons, ::oBarFolder:aControls[i]:cCaption )
next i




// REFRESCAR BOTONES. ANTIGUO CASO 3
IF LEN(aCaptionButtons)=LEN(acCaptions)


   nPos:=nPos-( (nMdiPos-1)*nBtnWidth )
   for i=1 to len( acCaptions )
       ::aBotonesFolder[i]:cCaption := acCaptions[i]
       ::aBotonesFolder[i]:nLeft:=nPos+((i-1)*nBtnWidth)
       ::aBotonesFolder[i]:bAction := HazBlock( i )
       ::aBotonesFolder[i]:lTransparent = .t.

         IF ::aBotonesFolder[i]:cCaption==::oBarFolder:oWnd:cCaption         // solapa activa
            ::aBotonesFolder[i]:nTop := 10
            ::aBotonesFolder[i]:nHeight := 34
            ::aBotonesFolder[i]:SetColor( CLR_BLACK, CLR_GRAY )
            ::aBotonesFolder[i]:nRound := 5
         ELSE
            ::aBotonesFolder[i]:nTop := 16
            ::aBotonesFolder[i]:nHeight := 34
            ::aBotonesFolder[i]:SetColor( CLR_HGRAY, CLR_GRAY)
            ::aBotonesFolder[i]:nRound := 0
         ENDIF

         ::aBotonesFolder[i]:Update()
         ::aBotonesFolder[i]:Refresh()
   next i

ENDIF

::Ajusta_botones_mdi()
    *::Refresh()  // no poner este refresh  OJOOOOOOOOOOOOO
::oBarFolder:Refresh()
::MOVER_VENTANAS_NO_VISIBLES(0)

::Super:Paint()

return(nil)


//-----------------------------------------------------------------------------
// Make code block with number of any MDI windows

FUNCTION HazBlock( x ) //CLASS TMdiChildFolder

Return &("{ || SelectMdi(" +LTrim(Str(x))+" ) }" )

//-----------------------------------------------------------------------------
// Make code block with number of any MDI windows

FUNCTION HazBlock2( oBoton ) //CLASS TMdiChildFolder

LOCAL X := oBoton:nId

Return &("{ || MakeTip(" +LTrim(Str(x))+" ) }" )
//-----------------------------------------------------------------------------

FUNCTION SelectMdi(nNumeroVentana)


if valtype(nNumeroVentana)="C"
   msginfo("he recibido un caracter "+nNumeroVentana)
endif


   oVentanaFrame:oWndClient:ChildActivate( oVentanaFrame:oWndClient:aWnd[nNumeroVentana] )


return(nil)

//--------------------------------------------------------------------------
// Return an array with all mdi windows in use
METHOD Genera_botones_mdi() CLASS TMdiChildFolder

LOCAL aDevolver:={}, i:=1


FOR i=1 TO LEN(::oWnd:oWndClient:aWnd)
   AADD(aDevolver, ::oWnd:oWndClient:aWnd[i]:cCaption )
NEXT i

RETURN( aDevolver )


//-----------------------------------------------------------------------------
METHOD BORRA_BOTON_TODAS() CLASS TMdiChildFolder

local i := 1

local aVentanas := ::Genera_botones_mdi()

local nDelete:=  0

local a2CaptionButtons:={}

if len(::oWnd:oWndClient:aWnd) = 0
   msgwait("Hasta pronto .....","Cerrando aplicación."+SPACE(20),1)
   quit
   return(nil)
endif


for i=1 to len(::oWnd:oWndClient:aWnd[1]:oBarFolder:aControls)      // GENERA UNA LISTA DE LOS BOTONES EXISTENTES EN LA 1º VENTANA (MENU)
   aadd(a2CaptionButtons, ::oWnd:oWndClient:aWnd[1]:oBarFolder:aControls[i]:cCaption )
next i

nDelete := QueElementoBorrar(a2CaptionButtons,aVentanas)
if nDelete = 0
   return(nil)
endif

for i = 1 to len ( aVentanas )
   if len( ::oWnd:oWndClient:aWnd[i]:aBotonesFolder ) < nDelete

   else
      ::oWnd:oWndClient:aWnd[i]:aBotonesFolder[nDelete]:Hide()
      ::oWnd:oWndClient:aWnd[i]:aBotonesFolder[nDelete]:End()
      aDel(::oWnd:oWndClient:aWnd[i]:aBotonesFolder,nDelete)
      aSize(::oWnd:oWndClient:aWnd[i]:aBotonesFolder, Len( ::oWnd:oWndClient:aWnd[i]:aBotonesFolder )-1 )
      ADel(::oWnd:oWndClient:aWnd[i]:oBarFolder:aControls, nDelete )
      ASize( ::oWnd:oWndClient:aWnd[i]:oBarFolder:aControls, Len( ::oWnd:oWndClient:aWnd[i]:oBarFolder:aControls ) - 1 )
   endif

   // Hacemos paint antes de continuar
   ::oWnd:oWndClient:aWnd[i]:paint()

next i

return(nil)

// ---------------------------------------------------------------------------
FUNCTION Que2ElementosCrear(nVentana,aVentanas,aBotones)

LOCAL aDevolver := {}
LOCAL X := 1
LOCAL Z := 1
LOCAL lEncontrado := .f.
LOCAL cBuscar := ""

FOR X=1 TO LEN(aVentanas)
   cBuscar:=aVentanas[x]
   FOR Z=1 TO LEN(aBotones)
      IF aBotones[z]:cCaption==cBuscar
         lEncontrado:=.t.
      ENDIF
   NEXT Z
   IF lEncontrado=.f.
      aadd(aDevolver,cBuscar)
   ENDIF
   lEncontrado:=.f.
NEXT X

return(aDevolver)

//-----------------------------------------------------------------------------
// DEVUELVE LA POSICION DEL ELEMENTO DEL PRIMER ARRAY QUE NO ESTA EN EL SEGUNDO ARRAY
FUNCTION QueElementoBorrar(aCaptionButtons,acCaptions)

local x:=0, z:=0
local cBuscar:=""
local nDevolver:=0
local lEncontrado:=.f.
for x:=1 to len(aCaptionButtons)
   cBuscar:=aCaptionButtons[x]
   lEncontrado:=.f.
   for z:=1 to len(acCaptions)
      IF cBuscar==acCaptions[z]
         lEncontrado=.t.
      ENDIF
   NEXT z
   IF lEncontrado=.f.
      nDevolver:=x
   ENDIF
next x

return(nDevolver)

// ---------------------------------------------------------------------------

METHOD GetNewMdiCaption( cTitle ) CLASS TMdiChildFolder

LOCAL nVentana := 0
LOCAL i := 1
LOCAL nPosA:=0, nPosB:=0
LOCAL cUltimoEncontrado := ""

LOCAL cDevolver:=""

FOR i=1 TO LEN( ::oWnd:oWndClient:aWnd )
      IF ::oWnd:oWndClient:aWnd[i]:cCaption = cTitle    // SOLO = , para que encuentre clientes pero no clientes [ ]
         ++nVentana
         cUltimoEncontrado = ::oWnd:oWndClient:aWnd[i]:cCaption
      ENDIF
NEXT i

IF nVentana = 0   // no ha encontrado ninguno
   RETURN( cTitle )
ELSE
   IF AT("[",cUltimoEncontrado) = 0
      ++nVentana
      RETURN( cTitle+" ["+ALLTRIM(STR(nVentana))+"]"  )
   ELSE
      nPosA := AT("[",cUltimoEncontrado)
      nPosB := AT("]",cUltimoEncontrado)
      nVentana:= VAL( SUBSTR( cUltimoEncontrado, nPosA+1, nPosB-(nPosA+1) ) )+1
      RETURN( cTitle+" ["+ALLTRIM(STR(nVentana))+"]" )
   ENDIF
ENDIF

RETURN( cTitle )

// nota : podemos crear la variables ::unique para que se seleccione la ventana en vez de crear una nueva



//-----------------------------------------------------------------------------

METHOD MOVER_VENTANAS_NO_VISIBLES(nDesplazamiento) CLASS TMdiChildFolder

local nPosicion:=10
local i:=0
local nBtnWidth := 119    // despues esto puede o debe ser una data o una variable estatica

nMdiPos := nMdiPos + nDesplazamiento
IF nMdiPos < 1 ; nMdiPos = 1 ; ENDIF
IF nMdiPos > LEN( ::oBarFolder:aControls ) ; nMdiPos = LEN( ::oBarFolder:aControls ) ; ENDIF

IF nMdiPos=1
   nPosicion:=10
ELSE
   nPosicion:=nPosicion-( (nMdiPos-1)*nBtnWidth )
ENDIF

for i=1 to len(::oBarFolder:aControls)

   ::oBarFolder:aControls[i]:nLeft:=nPosicion+((i-1)*nBtnWidth)

   IF ::oBarFolder:aControls[i]:nLeft<10
      ::oBarFolder:aControls[i]:nTop:=-100
   ELSE
      IF ::oBarFolder:aControls[i]:cCaption==::oBarFolder:oWnd:cCaption
         ::oBarFolder:aControls[i]:nTop:=10
      ELSE
         ::oBarFolder:aControls[i]:nTop:=16
      ENDIF
   ENDIF


next i

return(nil)



//--------------------------------------------------------------------------
METHOD MenuFolders( oButton, nRow, nCol ) CLASS TMdiChildFolder


LOCAL aVentanasMdi:=::Genera_botones_mdi()
LOCAL I:=1
local oMenu
LOCAL nRowMenu, nColMenu

IF oButton<>NIL
   nRowMenu:=oButton:nTop+oButton:oWnd:nTop+oButton:nHeight
   nColMenu:=oButton:nLeft
ELSE
   nRowMenu:=nRow
   nColMenu:=nCol
ENDIF


MENU oMenu POPUP
   FOR I=1 TO LEN(aVentanasMdi)
      IF aVentanasMdi[i]==Self:cCaption
         MENUITEM aVentanasMdi[i] OF oMenu CHECKED
      ELSE
         MENUITEM aVentanasMdi[i] OF oMenu
      ENDIF
   NEXT I
   SEPARATOR
   MENUITEM "Ir al menú / solapa 1"        OF oMenu FILE "W11_GO_FIRST.BMP"  ACTION ::GoToMenu()
   MENUITEM "Mover ventanas a la izquierda" OF oMenu FILE "W11_MDI_LEFT.BMP"  ACTION ::Mover_ventanas_no_visibles(-1)
   MENUITEM "Mover ventanas a la derecha"   OF oMenu FILE "W11_MDI_RIGHT.BMP" ACTION ::Mover_ventanas_no_visibles(+1)
   SEPARATOR
   MENUITEM "Cerrar" OF oMenu ACTION ::END() FILE "W11_CLOSE.BMP"
ENDMENU

FOR I=1 TO LEN(aVentanasMdi)
   oMenu:aItems[i]:bAction := HazBlock(i)
NEXT I

oMenu:Activate( nRowMenu,nColMenu, Self , .f. )

RETURN(NIL)

//-----------------------------------------------------------------------------

METHOD GoToMenu() CLASS TMdiChildFolder

LOCAL i := nMdiPos

DO WHILE .T.
   IF I = 1 ; EXIT ; ENDIF
   ::MOVER_VENTANAS_NO_VISIBLES(-1)
   --i
ENDDO

nMdiPos := 1
SelectMdi(1)

return(nil)


//-----------------------------------------------------------------------------

METHOD ReSize( nSizeType, nWidth, nHeight ) CLASS TMdiChildFolder

   ::CoorsUpdate()

   // New Alignment techniques
   if ::oTop != nil
      ::oTop:AdjTop()
   endif
   if ::oBottom != nil
      ::oBottom:AdjBottom()
   endif

   if ::oMsgBar != nil .and. ! ::oMsgBar == ::oBottom
      ::oMsgBar:Adjust()
   endif
   if ::oBar != nil .and. ! ::oBar == ::oTop
      ::oBar:Adjust()
   endif

   if ::oLeft != nil
      ::oLeft:AdjLeft()
   endif
   if ::oRight != nil
      ::oRight:AdjRight()
   endif

   if ::oClient != nil
      ::oClient:nTop := ::nTop+105
      ::oClient:nLeft := ::nLeft+15
      ::oClient:nRight := ::nRight-30
      ::oClient:nBottom := ::nBottom-25
      ::oClient:nWidth := ::nWidth-30
      ::oClient:nHeight := ::nHeight-120
   endif

   if ::OnResize != nil
      Eval( ::OnResize, Self )
   endif

   if ::bResized != nil
      Eval( ::bResized, nSizeType, nWidth, nHeight )
   endif


return(nil)


// ----------------------------------------------------------------------------

METHOD Crea_Folders() CLASS TMdiChildFolder      // crea los botones de la nueva ventana

LOCAL aVentanas:={}
LOCAL X:=1
LOCAL nVentana             // numero de la ventana nueva
LOCAL nBtnWidth  := 119      // DE MOMENTO NO CAMBIAR EL ANCHO DE LOS FOLDERS PUES VA CON UNA IMAGEN
LOCAL nBtnHeight := 28       // IDEM

LOCAL cNuevaVentana:=""

   aVentanas:=::Genera_botones_mdi()   // lista de ventas hija

   nVentana:=LEN(::oWnd:oWndClient:aWnd)

   FOR X:=1 TO LEN(aVentanas)
      AADD( ::oWnd:oWndClient:aWnd[nVentana]:aBotonesFolder, nil )
               @ 1,1 BTNBMP ::oWnd:oWndClient:aWnd[nVentana]:aBotonesFolder[LEN(::oWnd:oWndClient:aWnd[nVentana]:aBotonesFolder)] ;
                  PROMPT aVentanas[x] ;
                  SIZE nBtnWidth,nBtnHeight ;
                  OF ::oWnd:oWndClient:aWnd[nVentana]:oBarFolder ;
                  UPDATE COLOR CLR_GRAY, CLR_HGRAY ;
                  FLAT  /*2007*/ ;
                  PIXEL NOBORDER
   NEXT X
   ::Paint()

   // ahora creo los botones de esta nueva ventana en todas las anteriores
   FOR X:=1 TO LEN(aVentanas)-1  // PORQUE LA ULTIMA YA TIENE SUS BOTONES
      AADD( ::oWnd:oWndClient:aWnd[x]:aBotonesFolder, nil )
               @ 1,1 BTNBMP ::oWnd:oWndClient:aWnd[x]:aBotonesFolder[LEN(::oWnd:oWndClient:aWnd[x]:aBotonesFolder)] ;
                  PROMPT ::cCaption ;
                  SIZE nBtnWidth,nBtnHeight ;
                  OF ::oWnd:oWndClient:aWnd[x]:oBarFolder ;
                  UPDATE COLOR CLR_GRAY, CLR_HGRAY ;
                  FLAT  /*2007*/ ;
                  PIXEL NOBORDER
   NEXT X

return(nil)


