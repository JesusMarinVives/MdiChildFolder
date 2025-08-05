#include "Fivewin.ch"
#include "MdiChildFolder.ch"
#include "ribbon.ch"
//#include "xbrowse.ch"


//-----------------------------------------------------------------------------
FUNCTION MENU(oWndPrincipal,oApp)

LOCAL oWnd, oFont, oFont2, oBar
LOCAL oExBar, oPanel1

local lInvert := .t.
local cFile, oBt[6], oBtn
local oBrw, oPanel




DEFINE FONT oFont NAME "Segoe UI" SIZE 0,-20
DEFINE FONT oFont2 NAME "Segoe UI" SIZE 0,-12

DEFINE WINDOW MDICHILDFOLDER oWnd OF oWndPrincipal TITLE "Inicio" //GRADIENT { { 1, 0xFF8080, CLR_WHITE } }

    oBar := TBar():NewAt( 41, 0, 1440, 35,,, oWnd, .f.,,,.f. )
    oBar:SetColor(CLR_BLACK,RGB(240,240,240))
    oBar:bRClicked := { | a,b | oWnd:MenuFolders(,a+40,b) }   // cambia el menu de la TBAR por el menu de la App
    Botones_generales(oBar,oWndPrincipal,oApp)

    @2,160 BTNBMP oBtn OF oBar NOBORDER TRANSPARENT SIZE 120,30 PROMPT "Agradecimientos" CENTER FONT oFont2 COLOR CLR_BLUE ;
      ACTION MsgInfo("Realizado gracias a la colaboracion de (c) FiveTech 1993-2025, con su FiveWin for xHarbour 25.06 - June 2025 ","Agradecimiento muy especial para D. Antonio Linares")


    // Botones de menú

    @100,1 BTNBMP oBt[1] OF oWnd FILE "web.png" NOBORDER   UPDATE TRANSPARENT SIZE 350,95 PROMPT "Navegador web" LEFT FONT oFont ; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION ( OpcionWeb(oWndPrincipal,oApp) )
      oBt[1]:nRound := 25

    @200,1 BTNBMP oBt[2] OF oWnd FILE "IMAGEN.PNG"  NOBORDER UPDATE  TRANSPARENT SIZE 350,95 PROMPT "Visor de imagenes" LEFT FONT oFont ; //; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION VisorImagen("ESTADISTICA.jpg",oApp,oWndPrincipal)
      oBt[2]:nRound := 25

    @300,1 BTNBMP oBt[3] OF oWnd FILE "pdf.PNG"     NOBORDER UPDATE TRANSPARENT SIZE 350,95 PROMPT "Visor de PDFs" LEFT FONT oFont ; //; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION Pdf2025("nombre.pdf","1",,oApp,oWndPrincipal)
      oBt[3]:nRound := 25

    @400,1 BTNBMP oBt[4] OF oWnd FILE "EMPTY.PNG"     NOBORDER UPDATE  TRANSPARENT SIZE 350,95 PROMPT "Página en blanco" LEFT FONT oFont ; //; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION New(oApp,oWndPrincipal)
      oBt[4]:nRound := 25

    @500,1 BTNBMP oBt[5] OF oWnd FILE "EMPTY2.PNG"    NOBORDER TRANSPARENT SIZE 350,95 PROMPT "Con Ribbon superior" LEFT FONT oFont ; //; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION New2(oApp,oWndPrincipal)
      oBt[5]:nRound := 25

    @600,1 BTNBMP oBt[6] OF oWnd FILE "EMPTY3.PNG"    NOBORDER TRANSPARENT SIZE 350,95 PROMPT "Folder + SetControl()" LEFT FONT oFont ; //; // ACTION IF( Activa_MDI("Proveedores"), ,MI2MDI(oApp,oWndP) )
      ACTION New3(oApp,oWndPrincipal)
      oBt[6]:nRound := 25



   @76,0 IMAGE FILE "LINEA_HORIZONTAL.JPG" NOBORDER SIZE 2000,1 OF oWnd PIXEL      // CAMBIAR ESTO. EN VEZ DE IMAGEN, CREAR UN BITMAP O ALGO SIMILAR

ACTIVATE WINDOW oWnd ON PAINT ( Centra_menu(oBt,oWnd), Agradece(oBtn,oBar,oWnd) )
oFont:End()
oFont2:End()

return nil
//-----------------------------------------------------------------------------

STATIC FUNCTION Agradece(oBtn,oBar,oWnd)

oBar:nWidth:=oWnd:nWidth-2

oBtn:nLeft:=oBar:nWidth-oBtn:nWidth-18
return(nil)


STATIC FUNCTION Centra_menu(oBt,oWnd,oBtn)

local i:=1




FOR I=1 TO LEN(oBt)
   oBt[i]:nLeft :=  ( (oWnd:nWidth()-oBt[i]:nWidth-20 ) / 2 )
NEXT I


RETURN(NIL)


FUNCTION Botones_generales(oBar,oWndPrincipal,oApp)


LOCAL oBt1, oBt2, oBt3, oBt4, oBt5

   @0,0 BTNBMP oBt1 OF oBar FILE "W11_CLOSE.BMP"     SIZE 30,30 NOBORDER TRANSPARENT ;
      ACTION IF( len(oBar:oWnd:oWndClient:aWnd) = 1, oWndPrincipal:End(), oBar:oWnd:End() ) ;
      TOOLTIP "Cerrar ventana"
      // si es la ultima ventana cierra la aplicacion, en caso contrario cierra la ventana


   @0,30 IMAGE FILE "SEPARADOR.JPG" SIZE 1,30 OF oBar PIXEL NOBORDER

   @0,032 BTNBMP oBt2 OF oBar FILE "W11_GO_FIRST.BMP"  SIZE 30,30 NOBORDER TRANSPARENT ACTION oBar:oWnd:GoToMenu() TOOLTIP "Ir al menú / solapa 1"
   @0,062 BTNBMP oBt3 OF oBar FILE "W11_MDI_LEFT.BMP"  SIZE 30,30 NOBORDER TRANSPARENT ACTION oBar:oWnd:Mover_ventanas_no_visibles(-1) TOOLTIP "Mover ventana a la izquierda"
   @0,092 BTNBMP oBt4 OF oBar FILE "W11_MDI_RIGHT.BMP" SIZE 30,30 NOBORDER TRANSPARENT ACTION oBar:oWnd:Mover_ventanas_no_visibles(+1) TOOLTIP "Mover ventana a la derecha"
   @0,122 BTNBMP oBt5 OF oBar FILE "W11_SELECT.BMP"    SIZE 30,30 NOBORDER TRANSPARENT ACTION oBar:oWnd:MenuFolders(oBt5,0,152) TOOLTIP "Menu ventanas"

   @0,153 IMAGE FILE "SEPARADOR.JPG" SIZE 1,30 OF oBar PIXEL NOBORDER


return(nil)




//------------------------------------------------------------------------------
FUNCTION Crea_Ribbon2(oWnd,oWndPrincipal,oApp)

#define _nClrPaneRB       RGB( 218, 218, 218 )
#define _nClrBoxOutRB     RGB( 240, 240, 240 )
#define _nClrBoxInRB      RGB( 240, 240, 240 )
#define _nClrBoxSelOut    RGB( 240, 240, 240 )
#define _nClrBoxSelIn  := RGB( 240, 240, 240 )
#define _aGradRB          { { 1, RGB( 240, 240, 240 ), RGB( 240, 240, 240 ) } }
#define _aGradFldRB       {|nOpt| iif( nOpt == oRBar:nStart, { { 1, RGB( 240, 240, 240 ), RGB( 240, 240, 240 ) } },;
                                                                 { { 1, RGB( 240, 240, 240 ), RGB( 240, 240, 240 ) } } ) }
#define _aGradHighRB      { { 1, RGB(178, 178, 178 ), RGB( 178, 178, 178 ) } }
#define _aGradOverRB      { { 1, RGB( 178, 178, 178 ), RGB( 178, 178, 178 ) } }
#define _nCtrlFrGround    RGB( 255, 255, 255 )
#define _nCtrlBkGround    RGB( 106, 106, 106 )
#define _nClrBoxOut       RGB( 160, 160, 160 )
#define _nClrBoxIn        RGB( 160, 160, 160 )
#define _nClrTxt          RGB( 128,128,128 ) //RGB( 0, 0, 0 )
#define _bClrGradNormal   {|lPressed| iif( lPressed, { { 1, _nClrBoxOut, _nClrBoxOut } },;
                                                     { { 1, _nClrBoxOut, _nClrBoxOut } } ) }
#define _aClrGradUnder    {|| { { 1, _nClrBoxOut, _nClrBoxOut } } }
#define _aClrGradBack     { { 1, _nClrBoxOut, _nClrBoxOut } }

   local oRBar
   local oMenu
   local oGr, oGr1, oGr2, oGr3, oGr4
   local oBtn,   oBtn1,  oBtn2,  oBtn3,  oBtn4, oBtn5
   local oBtn6,  oBtn7,  oBtn8,  oBtn9,  oBtn10
   local oBtn11, oBtn12, oBtn13, oBtn14, oBtn15
   local oBtn16, oBtn17, oBtn18, oBtn19, oBtn20
   local oBtn21, oBtn22, oBtn23, oBtn24, oBtn25
   local oBtn26, oBtn27, oBtn28, oBtn29, oBtn30
   local oBtn31, oBtn32, oBtn33, oBtn34, oBtn35
   local oSay1, oChk1, lVal1 := .T.
   local oTBtn0, oTBtn1, oTBtn2, oTBtn3
   local aClrMenu1 := { { 0.5, RGB( 69, 124, 188 ), RGB( 41, 93, 171 ) }, ;
              	       { 0.5, RGB( 26, 64, 136 ), RGB( 56, 135, 191 ) } }
   local aClrMenu2 := { { 0.5, RGB( 123, 178, 236 ), RGB( 71, 126, 205 ) }, ;
              	       { 0.5, RGB( 17, 78, 175 ), RGB( 128, 225, 255 ) } }

   local aDlgs := { ' Configuracion ', ' Ficheros ', ' Informes ', ' Ayuda ' }


   MENU oMenu POPUP 2007
      MENUITEM "Style Set" FILE "..\bitmaps\styleset161.BMP"
      MENUITEM "Colors"
      MENUITEM "Font"
   ENDMENU


    oRBar := TRibbonBar():New( oWnd, aDlgs,,,, 140, 30, _nClrPaneRB, _nClrBoxOutRB, _nClrBoxInRB,,;
        _nClrBoxSelOut, _aGradRB, _aGradFldRB, _aGradHighRB, _aGradOverRB,,,.t.,,)



           // Change the colors of the tabs
        AFill( oRBar:aClrTabTxt, { | oSelf, nPrompt | If( nPrompt == oSelf:nOption, CLR_BLACK,;
            If( oRBar:nOverPrompt( ScreenToClient( oRBar:hWnd, GetCursorPos() )[ 1 ], ScreenToClient( oRBar:hWnd, GetCursorPos() )[ 2 ] ) == nPrompt, CLR_BLACK, _nClrTxt ) ) } )





   BackStage( oRBar )

   oRBar:nLeftMargin = 120
   oRBar:CalcPos()



   oTBtn0 = TRBtn():New( 6, 005,,, "w11_close.bmp", {|| ( oWnd:End() ) }, oRBar)
   oTBtn0:aGradiant := { { 0.3, RGB(218,218,218), RGB(218,218,218) }, { 0.7, RGB(218,218,218), RGB(218,218,218) } }
   oTbtn0:cTooltip := "Cerrar"

   oTBtn1 = TRBtn():New( 6, 030,,, "..\..\bitmaps\16x16\vars.bmp", {|| MsgAlert("otra opcion") }, oRBar )
   oTBtn1:aGradiant := { { 0.3, RGB(218,218,218), RGB(218,218,218) }, { 0.7, RGB(218,218,218), RGB(218,218,218) } }
   oTbtn1:cTooltip := "Ventas"

   oTBtn3 = TRBtn():New( 6, 080,,, "..\..\bitmaps\16x16\faces.bmp", {|| MsgAlert("opcion 2") }, oRBar )
   oTBtn3:aGradiant := { { 0.3, RGB(218,218,218), RGB(218,218,218) }, { 0.7, RGB(218,218,218), RGB(218,218,218) } }
   oTbtn3:cTooltip := "Clientes"

   ADD GROUP oGr RIBBON oRBar TO OPTION 1 PROMPT "Clipboard" width 130 //BITMAP "..\bitmap\fivetech.BMP"

   ADD GROUP oGr1 RIBBON oRBar TO OPTION 1 PROMPT "Font" WIDTH 205 //GRADIANT { { 0.23, RGB( 218, 229, 243 ), RGB( 174, 150, 169 ) }, { 0.77, RGB( 174, 150, 169 ), RGB( 218, 229, 243 ) } }

   ADD GROUP oGr2 RIBBON oRBar TO OPTION 1 PROMPT "Paragraph" WIDTH 215

   ADD GROUP oGr3 RIBBON oRBar TO OPTION 1 PROMPT "Styles" WIDTH 75 BITMAP "..\bitmaps\style16.BMP"

   ADD GROUP oGr4 RIBBON oRBar TO OPTION 1 PROMPT "Editing"

   @ 2,5 ADD BUTTON oBtn1 PROMPT "Paste" BITMAP "..\..\bitmaps\PASTE32.BMP" GROUP oGr ACTION ( msginfo("he") ) ;
   SPLITPOPUP ROUND SIZE 50,65

   @ 2, 55 ADD BUTTON oBtn2 GROUP oGr BITMAP "..\..\bitmaps\cut16.BMP" ;
     SIZE 60, 20 PROMPT "Cut"  MOSTLEFT round ;
     action ( msginfo( "Cut" ) )

   @ 24, 55 ADD BUTTON oBtn3 GROUP oGr BITMAP "..\..\bitmaps\copy16.BMP" ;
     SIZE 65, 20 PROMPT "Copy"  MOSTLEFT round ;
     action( msginfo( "Copy" ) )

   @ 46, 55 ADD BUTTON oBtn4 GROUP oGr BITMAP "..\..\bitmaps\paste16.BMP" ;
     SIZE 70, 20 PROMPT "Paste"  MOSTLEFT round ;
     action( msginfo( "Paste" ) )

   @ 10, 05 ADD BUTTON oBtn5 GROUP oGr1 BITMAP "..\..\bitmaps\bold16.bmp" GROUPBUTTON FIRST SIZE 25, 20 ROUND ;
   ACTION( oBtn5:lSelected := !oBtn5:lSelected )

   @ 10, 30 ADD BUTTON oBtn6 GROUP oGr1 BITMAP "..\..\bitmaps\italic16.bmp" GROUPBUTTON SIZE 25, 20 ROUND ;
      ACTION( oBtn6:lSelected := !oBtn6:lSelected )

   @ 10, 55 ADD BUTTON oBtn7 GROUP oGr1 BITMAP "..\..\bitmaps\underline16.bmp" GROUPBUTTON SIZE 35, 20 ROUND Popup

   @ 10, 90 ADD BUTTON oBtn8 GROUP oGr1 BITMAP "..\..\bitmaps\strikethru16.bmp" GROUPBUTTON SIZE 25, 20 ROUND;
      ACTION( oBtn8:lSelected := !oBtn8:lSelected )


   @ 10, 115 ADD BUTTON oBtn9 GROUP oGr1 BITMAP "..\..\bitmaps\subindex16.bmp" GROUPBUTTON SIZE 25, 20 ROUND;
      ACTION( oBtn9:lSelected := !oBtn9:lSelected, oBtn10:lSelected := .f., oBtn10:Refresh() )

   @ 10, 140 ADD BUTTON oBtn10 GROUP oGr1 BITMAP "..\..\bitmaps\superindex16.bmp" GROUPBUTTON SIZE 25, 20 ROUND ;
      ACTION( oBtn10:lSelected := !oBtn10:lSelected, oBtn9:lSelected := .f., oBtn9:Refresh() )

   @ 10, 165 ADD BUTTON oBtn11 GROUP oGr1 BITMAP "..\..\bitmaps\casing16.bmp" GROUPBUTTON END SIZE 35, 20 ROUND POPUP


   @ 40, 05 ADD BUTTON oBtn11 GROUP oGr1 BITMAP "..\..\bitmaps\hilight16.bmp" GROUPBUTTON FIRST SIZE 35, 20 ROUND POPUP

   @ 40, 40 ADD BUTTON oBtn12 GROUP oGr1 BITMAP "..\..\bitmaps\fontcolor16.bmp" GROUPBUTTON END SIZE 35, 20 ROUND POPUP

   @ 40, 100 ADD BUTTON oBtn13 GROUP oGr1 BITMAP "..\..\bitmaps\fontsizeincrease16.bmp" GROUPBUTTON FIRST SIZE 25, 20 ROUND


   @ 40, 125 ADD BUTTON oBtn14 GROUP oGr1 BITMAP "..\..\bitmaps\fontsizedecrease16.bmp" GROUPBUTTON END SIZE 25, 20 ROUND


   @ 40, 175 ADD BUTTON oBtn16 GROUP oGr1 BITMAP "..\..\bitmaps\style16.bmp" SIZE 25, 20 ROUND BORDER

   @ 64, 70 ADD BUTTON oChk1 GROUP oGr1 BITMAP "..\..\bitmaps\checkon.bmp" MOSTLEFT SIZE 85, 18 PROMPT "Checkbox" ;
      ACTION ( lVal1 := ! lVal1, oChk1:SetFile( If( lVal1, "..\bitmaps\checkon.bmp", "..\bitmaps\checkoff.bmp" ) ) )


   @ 10, 05 ADD BUTTON oBtn17 GROUP oGr2 BITMAP "..\..\bitmaps\unorderedlist16.bmp" GROUPBUTTON FIRST SIZE 35, 20 ROUND POPUP

   @ 10, 40 ADD BUTTON oBtn18 GROUP oGr2 BITMAP "..\..\bitmaps\orderedlist16.bmp" GROUPBUTTON SIZE 35, 20 ROUND POPUP

   @ 10, 75 ADD BUTTON oBtn19 GROUP oGr2 BITMAP "..\..\bitmaps\multilevellist16.bmp" GROUPBUTTON END SIZE 35, 20 ROUND ;
     POPUP MENU oMenu

   @ 10, 110 ADD BUTTON oBtn20 GROUP oGr2 BITMAP "..\..\bitmaps\textalignleft16.bmp" GROUPBUTTON FIRST SIZE 25, 20 ROUND ;
   ACTION( ChangeSelect( { oBtn20, oBtn21, oBtn22, oBtn23 } ) )

   @ 10, 135 ADD BUTTON oBtn21 GROUP oGr2 BITMAP "..\..\bitmaps\textaligncenter16.bmp" GROUPBUTTON SIZE 25, 20 ROUND ;
      ACTION( ChangeSelect( { oBtn21, oBtn20, oBtn22, oBtn23 } ) )

   @ 10, 160 ADD BUTTON oBtn22 GROUP oGr2 BITMAP "..\..\bitmaps\textalignright16.bmp" GROUPBUTTON SIZE 25, 20 ROUND;
      ACTION( ChangeSelect( { oBtn22, oBtn21, oBtn20, oBtn23 } ) )

   @ 10, 185 ADD BUTTON oBtn23 GROUP oGr2 BITMAP "..\..\bitmaps\textalignjustify16.bmp" GROUPBUTTON END SIZE 25, 20 ROUND;
      ACTION( ChangeSelect( { oBtn23, oBtn21, oBtn22, oBtn20 } ) )


   @ 40, 05 ADD BUTTON oBtn24 GROUP oGr2 BITMAP "..\..\bitmaps\fill16.bmp" GROUPBUTTON FIRST SIZE 35, 20 ROUND POPUP

   @ 40, 40 ADD BUTTON oBtn25 GROUP oGr2 BITMAP "..\..\bitmaps\borderbottom16.bmp" GROUPBUTTON END SIZE 35, 20 ROUND

   @ 40, 80 ADD BUTTON oBtn26 GROUP oGr2 BITMAP "..\..\bitmaps\indentdecrease16.bmp" GROUPBUTTON FIRST SIZE 25, 20 ROUND

   @ 40, 105 ADD BUTTON oBtn27 GROUP oGr2 BITMAP "..\..\bitmaps\indentincrease16.bmp" GROUPBUTTON END SIZE 25, 20 ROUND

   @ 40, 135 ADD BUTTON oBtn28 GROUP oGr2 BITMAP "..\..\bitmaps\sort16.bmp" SIZE 25, 20 ROUND BORDER

   @ 40, 160 ADD BUTTON oBtn29 GROUP oGr2 BITMAP "..\..\bitmaps\paragraphspacing16.bmp" SIZE 25, 20 ROUND BORDER

   @ 40, 185 ADD BUTTON oBtn30 GROUP oGr2 BITMAP "..\..\bitmaps\invisiblechars16.bmp" SIZE 25, 20 ROUND BORDER

   @ 3,5 ADD BUTTON oBtn31 PROMPT "Change"+CRLF+"Styles" BITMAP "..\..\bitmaps\stylechange32.BMP" GROUP oGr3 MENU oMenu ;
     SPLITPOPUP ROUND SIZE 65,75 TOP

   @ 2,5 ADD BUTTON oBtn32 PROMPT "Find" BITMAP "..\..\bitmaps\find32.BMP" GROUP oGr4 ;
     SPLITPOPUP ROUND SIZE 50,65

   @ 2, 55 ADD BUTTON oBtn33 GROUP oGr4 BITMAP "..\..\bitmaps\replace16.BMP" ;
     SIZE 80, 20 PROMPT "Replace"  MOSTLEFT round ;
     ACTION msginfo( "Replace" )

   @ 24, 55 ADD BUTTON oBtn34 GROUP oGr4 BITMAP "..\..\bitmaps\goto16.BMP" ;
     SIZE 65, 20 PROMPT "Go To"  MOSTLEFT round ;
     ACTION msginfo( "Go To" )

   @ 46, 55 ADD BUTTON oBtn35 GROUP oGr4 BITMAP "..\..\bitmaps\select16.BMP" ;
     SIZE 70, 20 PROMPT "Select"  MOSTLEFT round POPUP




return nil


static function changeSelect()


return(nil)



//----------------------------------------------------------------------------//

Function BackStage( oRBar )




   local  oBackStage

   DEFINE BACKSTAGE oBackStage

   DEFINE BSBUTTON OF oBackStage PROMPT "Save" ;
          BITMAP "..\bitmaps\alphabmp\bs_save.bmp" ACTION Msginfo( oOpt:cPrompt );
          GRADIENT { { 1, nRGB(  255, 255, 0 ), nRGB( 255, 255, 255 ) } }

   DEFINE BSBUTTON OF oBackStage PROMPT "Save As" ;
          BITMAP "..\bitmaps\alphabmp\bs_saveas.bmp" ACTION Msginfo( oOpt:cPrompt );
          GRADIENT { { 1,  nRGB( 242, 96, 96 ), nRGB( 195, 37, 37 ) } };
          COLORTEXT CLR_BLACK, CLR_WHITE

   DEFINE BSBUTTON OF oBackStage PROMPT "Open" ;
          BITMAP "..\bitmaps\alphabmp\bs_open.bmp" ACTION Msginfo( oOpt:cPrompt )

   DEFINE BSBUTTON OF oBackStage PROMPT "Close";
          BITMAP "..\bitmaps\alphabmp\bs_close.bmp" ACTION Msginfo( oOpt:cPrompt )


   DEFINE BSSELECT OF oBackStage PROMPT "Information";
          COLORTEXT NIL, CLR_HRED ACTION Msginfo( oOpt:cPrompt )

   DEFINE BSSELECT OF oBackStage PROMPT "New" ACTION Msginfo( oOpt:cPrompt )

   DEFINE BSSELECT OF oBackStage PROMPT "Print" ACTION Msginfo( oOpt:cPrompt )

   DEFINE BSSELECT OF oBackStage PROMPT "Save / Send" ACTION Msginfo( oOpt:cPrompt );
      GRADIENT { { 1, nRGB(  255, 255, 0 ), nRGB( 255, 255, 255 ) } }

   DEFINE BSSELECT OF oBackStage PROMPT "Help" ACTION Msginfo( oOpt:cPrompt );
          COLORS nRGB( 242, 96, 96 ), nRGB( 195, 37, 37 )

   DEFINE BSBUTTON OF oBackStage PROMPT "Option" ;
          BITMAP "..\bitmaps\alphabmp\bs_options.bmp" ACTION Msginfo( oOpt:cPrompt )

   DEFINE BSBUTTON OF oBackStage PROMPT "Exit" ;
          BITMAP "..\bitmaps\alphabmp\bs_exit.bmp" ACTION Msginfo( oRBar:oWnd:End() )




   SET BACKSTAGE oBackStage TO oRBar


return nil


