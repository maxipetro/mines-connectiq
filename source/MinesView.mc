import Toybox.Graphics;
import Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.WatchUi;

class MinesView extends WatchUi.View 
{
    var screen_width;
    var screen_height;

    var position_x;
    var position_y;

    var cell_size;
    
    function initialize() 
    {
        View.initialize();
    }

    // Load your resources here
    function onLayout(dc as Dc) as Void 
    {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void 
    {
    }

    // Update the view
    function onUpdate(dc as Dc) as Void 
    {
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);
        dc.clear();
        
        getApp().engine.update();
        
        var n_cells = getApp().n_cells;

        screen_width = dc.getWidth();
        screen_height = dc.getHeight();

        var ratio = screen_width / 260.0f;


        var center_x = screen_width/2;
        var center_y = screen_height/2;

        var target_field_width =  Math.cos(Math.PI/4)*screen_width;
        var target_field_height =  Math.sin(Math.PI/4)*screen_height;

        //var cell_size = 25;

        cell_size = (target_field_width/n_cells).toNumber();

        // System.println(target_field_width);
        // System.println(cell_size);

        position_x = center_x - (cell_size*n_cells)/2;
        position_y = center_y - (cell_size*n_cells)/2;

        //draw cursor
        var cursor_pos = getApp().engine.getCursor();

        var frame_width = Math.round(1*ratio).toNumber();

        dc.setPenWidth(frame_width);

        //draw the cells
        for(var x = 0; x < n_cells; x++)
        {
            for(var y = 0; y < n_cells; y++)
            {
                var cell = getApp().engine.getCell(x, y);

                //we scale the font according to the cell size
                var font_size = (ratio*(4.0f + 12.0f*(12.0f / getApp().engine.getFieldSize()))).toNumber();
                // System.println(5.0f + 10.0f*(10.0f / getApp().engine.getFieldSize()));

                var font = null;
                
                //not all devices support scaling of fonts
                if(Graphics has :getVectorFont)
                {
                    font = Graphics.getVectorFont({:face => ["RobotoCondensedBold","RobotoRegular"], :size => font_size});
                }

                else
                {   
                    if(font_size > 25)
                    {
                        font = Graphics.FONT_XTINY;
                    }

                    // else if ((font_size >= 20) && (screen_width <= 280))
                    // {
                    //     font = Graphics.FONT_XTINY;
                    // }

                    
                    else 
                    {
                        font = WatchUi.loadResource(Rez.Fonts.custom_font_small);
                    }

                }
                
                // System.println(font_size);


                if(cell == CELL_UNDISCOVERED || cell == CELL_TO_DISCOVER)
                {
                    dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
                    dc.fillRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);
                }

                else if(cell == CELL_UNDISCOVERED_FLAGGED)
                {
                    dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
                    dc.fillRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);
                    
                    //dc.setColor(Graphics.COLOR_DK_RED, Graphics.COLOR_LT_GRAY);
                    dc.setColor(Graphics.COLOR_DK_RED, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(position_x + x*cell_size + cell_size/2, position_y + y*cell_size, font, "F", Graphics.TEXT_JUSTIFY_CENTER);

                }

                else if(cell == CELL_EMPTY)
                {
                    // dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
                    // dc.fillRectangle(position_x + cursor_pos[0]*cell_size, position_y + cursor_pos[1]*cell_size, cell_size, cell_size);
                    
                    dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
                    dc.fillRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);
                    
                }

                else if(cell == CELL_MINE)
                {
                    dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
                    dc.fillRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);

                    //dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_DK_GRAY);
                    dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(position_x + x*cell_size + cell_size/2, position_y + y*cell_size, font, "x", Graphics.TEXT_JUSTIFY_CENTER);
                }
                
                else
                {   
                    dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
                    dc.fillRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);

                    var current_cell = getApp().engine.getCell(x, y);
                    var text_color = field_colors[current_cell];
                    
                    //dc.setColor(text_color, Graphics.COLOR_DK_GRAY);
                    dc.setColor(text_color, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(position_x + x*cell_size + cell_size/2, position_y + y*cell_size, font, getApp().engine.getCell(x, y), Graphics.TEXT_JUSTIFY_CENTER);
                }

                //draw the frame
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
                dc.drawRectangle(position_x + x*cell_size, position_y + y*cell_size, cell_size, cell_size);

            }
        }

        //draw the cursor
        dc.setColor(Graphics.COLOR_DK_RED, Graphics.COLOR_BLACK);
        dc.drawRectangle(position_x + cursor_pos[0]*cell_size, position_y + cursor_pos[1]*cell_size, cell_size, cell_size);


        //draw the timer
        if(Application.Properties.getValue("ShowTimer") == true)
        {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawText(center_x, position_y + cell_size*n_cells, Graphics.FONT_TINY, getApp().engine.getSecondsElapsed(), Graphics.TEXT_JUSTIFY_CENTER);
        }

        //draw the settings icon
        if(Application.Properties.getValue("ShowSettingsButton") == true)
        {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);

            //We draw a gear symbol
            
            // Gear dimensions
            var outerRadius = 10;
            var innerRadius = 4;
            var toothWidth = 3;
            var toothLength = 5;
            var numTeeth = 8;

            var iconX = center_x;
            // var iconY =  outerRadius + innerRadius + 2;
            var iconY = (center_y - (cell_size*n_cells)/2)/2;

            // Set drawing color
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

            // Draw outer circle
            dc.drawCircle(iconX, iconY, outerRadius);

            // Draw inner circle (hole)
            dc.drawCircle(iconX, iconY, innerRadius);

            // Draw rectangular teeth around the gear
            for (var i = 0; i < numTeeth; i++) 
            {
                var angle = (2 * Math.PI / numTeeth) * i;

                // Calculate center of tooth
                var midX = iconX + (outerRadius + toothLength / 2) * Math.cos(angle);
                var midY = iconY + (outerRadius + toothLength / 2) * Math.sin(angle);

                // Calculate orientation for rotated rectangle
                var dx = Math.cos(angle) * (toothLength / 2);
                var dy = Math.sin(angle) * (toothLength / 2);
                var px = Math.sin(angle) * (toothWidth / 2);
                var py = -Math.cos(angle) * (toothWidth / 2);

                // Rectangle corners
                var x1 = midX - dx - px;
                var y1 = midY - dy - py;
                var x2 = midX - dx + px;
                var y2 = midY - dy + py;
                var x3 = midX + dx + px;
                var y3 = midY + dy + py;
                var x4 = midX + dx - px;
                var y4 = midY + dy - py;

                // Draw each tooth as a polygon (rectangle)
                dc.drawLine(x1, y1, x2, y2);
                dc.drawLine(x2, y2, x3, y3);
                dc.drawLine(x3, y3, x4, y4);
                dc.drawLine(x4, y4, x1, y1);
            }
        }


        if(getApp().engine.getStatus() == STATUS_LOST)
        {
        
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_BLACK);
            dc.drawText(center_x, 10 , Graphics.FONT_TINY,"Lost!",Graphics.TEXT_JUSTIFY_CENTER);

        }

        if(getApp().engine.getStatus() == STATUS_WON)
        {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_BLACK);
            dc.drawText(center_x,10 , Graphics.FONT_TINY,"Won!",Graphics.TEXT_JUSTIFY_CENTER);

        }

    }

    public function handleTap(x, y)
    {   
        var n_cells = getApp().n_cells;
        var curs = getCursorPosTap(x,y);

        if((curs[0] < n_cells && curs[1] < n_cells) && (curs[0] >= 0 && curs[1] >= 0))
        {
            if(Application.Properties.getValue("UseTouchTap") == true)
            {
                getApp().engine.setCursor(curs[0] , curs[1]);

                WatchUi.requestUpdate();
            }
        }

        else if(Application.Properties.getValue("ShowSettingsButton") == true)
        {
            var iconX = screen_width/2;
            var iconY = (screen_height/2 - (cell_size*(getApp().n_cells))/2)/2;

            var dx = x - iconX;
            var dy = y - iconY;
            var distanceSquared = dx * dx + dy * dy;

            //14 is the size of the gear symbol
            if (distanceSquared <= 14 * 14) 
            {
                // Settings icon is tapped
                if(getApp().delegate != null)
                {
                    getApp().delegate.onMenu();
                }
            }

        }
    }

    private function getCursorPosTap(x, y)
    {

        var x_rel = x - position_x;
        var y_rel = y - position_y;

        if(x_rel < 0 || y_rel < 0)
        {
            return [-1,-1];
        }

        else
        {
            var curs_x = (x_rel / cell_size).toNumber();
            var curs_y = (y_rel / cell_size).toNumber();

            return [curs_x, curs_y];
        }
    }

    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void 
    {

    }

}

var field_colors = [Graphics.COLOR_WHITE, Graphics.COLOR_BLUE, Graphics.COLOR_GREEN, Graphics.COLOR_ORANGE, Graphics.COLOR_DK_BLUE, Graphics.COLOR_DK_RED, Graphics.COLOR_DK_GREEN, Graphics.COLOR_BLACK, Graphics.COLOR_LT_GRAY];
