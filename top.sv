module PanelDisplay (
  input logic clk,
  input logic rst,
  input logic player1_up,
  input logic player1_down,
  input logic player2_up,
  input logic player2_down,
  input logic switch,
  output logic hsync,
  output logic vsync,
  output logic [3:0] red,
  output logic [3:0] green,
  output logic [3:0] blue,
  output logic [5:0] p1_score,
  output logic [5:0] p2_score
);

logic[1:0] s_reg1;
logic p1_up;
always_ff @(posedge clk) begin
 if (rst) 
 s_reg1 <= 2'b00;
 else begin
 s_reg1[1] <= s_reg1[0];
 s_reg1[0] <= player1_up;
 end
 end
 assign p1_up = s_reg1[1];
 
 logic[1:0] s_reg2;
 logic p1_down;
always_ff @(posedge clk) begin
 if (rst) 
 s_reg2 <= 2'b00;
 else begin
 s_reg2[1] <= s_reg2[0];
 s_reg2[0] <= player1_down;
 end
 end
 assign p1_down = s_reg2[1];
 
 logic[1:0] s_reg3;
 logic p2_up;
always_ff @(posedge clk) begin
 if (rst) 
 s_reg3 <= 2'b00;
 else begin
 s_reg3[1] <= s_reg3[0];
 s_reg3[0] <= player2_up;
 end
 end
 assign p2_up = s_reg3[1];
 
 logic[1:0] s_reg4;
 logic p2_down;
always_ff @(posedge clk) begin
 if (rst) 
 s_reg4 <= 2'b00;
 else begin
 s_reg4[1] <= s_reg4[0];
 s_reg4[0] <= player2_down;
 end
 end
 assign p2_down = s_reg4[1];
 
 logic pxlClk;

 always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      pxlClk <= 1'b1;
    end else begin
      pxlClk <= ~pxlClk;
    end
  end

  // VGA counters
  logic [10:0] h_counter;
  logic [9:0] v_counter;

  // Edge detector
  logic move_enable;
  
     edge_detector edge_detector_inst(
    .clk(clk),
    .rst(rst),
    .vsync(vsync),
    .move_enable(move_enable));
  
  logic valid_move_p1;
  logic valid_move_p2;
      
  check_valid player1(.Up(player1_up),
                      .Down(player1_down),
                      .valid_move(valid_move_p1));
  
   check_valid player2(.Up(player2_up),
                      .Down(player2_down),
                      .valid_move(valid_move_p2));

  logic x_direction; // 0: left, 1: right
  logic y_direction; // 0: down, 1: up
  
  // square limits
  logic [10:0] square_x1; // left limit
  logic [10:0] square_x2; // right limit
  logic [9:0] square_y1; // upper limit
  logic [9:0] square_y2; // down limit
 
  logic [10:0] player1_upper_limit;
  logic [10:0] player1_down_limit;
  logic [10:0] player2_upper_limit;
  logic [10:0] player2_down_limit;


  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      h_counter <= 0;
      v_counter <= 0;
      hsync <= 1'b0;
      vsync <= 1'b0;
      red <= 4'b0000;
      green <= 4'b0000;
      blue <= 4'b0000;
      square_x1 <= 390;
      square_x2 <= 410;
      square_y1 <= 290;
      square_y2 <= 310;
      x_direction <= 1;
      y_direction <= 1;
      player1_upper_limit <= 300;
      player1_down_limit <= 370;
      player2_upper_limit <= 300; 
      player2_down_limit <= 370;
      p1_score <= 0;
      p2_score <= 0;
    end else begin
      if (pxlClk) begin
        if (h_counter == 1039) begin
          h_counter <= 0;
          if (v_counter == 665) begin
            v_counter <= 0;
          end else begin
            v_counter <= v_counter + 1;
          end
        end else begin
          h_counter <= h_counter + 1;
        end
        if ((h_counter > 856) && (h_counter < 976)) begin
          hsync <= 0;
        end else begin
          hsync <= 1;
        end
        if ((v_counter > 637) && (v_counter < 643)) begin
          vsync <= 0;
        end else begin
          vsync <= 1;
        end
        if (((h_counter >= 200) && (h_counter < 215) && (v_counter >= player1_upper_limit) && (v_counter < player1_down_limit) ||
             (h_counter >= 215) && (h_counter < 585) && (v_counter >= 150) && (v_counter < 165) ||
             (h_counter >= 215) && (h_counter < 585) && (v_counter >= 435) && (v_counter < 450) ||
             (h_counter >= 585) && (h_counter < 600) && (v_counter >= player2_upper_limit) && (v_counter < player2_down_limit) ||
             (h_counter >= square_x1) && (h_counter < square_x2) && (v_counter >= square_y1) && (v_counter < square_y2))) begin
          red <= 4'b1111;
          green <= 4'b1111;
          blue <= 4'b1111;
             end
        else begin
          red <= 4'b0000;
          green <= 4'b0000;
          blue <= 4'b0000;
        end
      

		// Square movement
        if (move_enable & switch) begin
          if (square_x2 == 585) begin
             if((square_y1 >= player2_upper_limit) && (square_y2 < player2_down_limit) || ((square_y1 < player2_down_limit)&&(square_y2 > player2_down_limit)) || ((square_y2 > player2_upper_limit) && (square_y1 < player2_upper_limit))) begin
             square_x1 <= square_x1 - 5;
	         square_x2 <= square_x2 - 5;
		     x_direction <= 1'b0;
		    end else begin
		     p1_score <= p1_score + 1; 
		     x_direction <= 1'b0;
             square_x1 <= 390;
             square_x2 <= 410;
             square_y1 <= 290;
             square_y2 <= 310;
            end
 end else if (square_x1 == 215) begin
          if((square_y1 >= player1_upper_limit) && (square_y2 < player1_down_limit) || ((square_y1 < player1_down_limit)&&(square_y2 > player1_down_limit)) || ((square_y2 > player1_upper_limit) && (square_y1 < player1_upper_limit))) begin
             square_x1 <= square_x1 + 5;
	   	     square_x2 <= square_x2 + 5;
             x_direction <= 1'b1; 
           end else begin
             p2_score <= p2_score + 1; 
		     x_direction <= 1'b1;
             square_x1 <= 390;
             square_x2 <= 410;
             square_y1 <= 290;
             square_y2 <= 310;
            end
         end else begin
             if(x_direction) begin
		       square_x1 <= square_x1 + 5;
		 	   square_x2 <= square_x2 + 5;
		   end
		else begin
		  	   square_x1 <= square_x1 - 5;
		       square_x2 <= square_x2 - 5;
		end	
	//end	
		if (square_y1 == 165) begin
           square_y1 <= square_y1 + 5;
		   square_y2 <= square_y2 + 5;
           y_direction <= 1'b1; 
       	 end
            
 /*else*/if (square_y2 == 435 ) begin
           square_y1 <= square_y1 - 5;
	       square_y2 <= square_y2 - 5;
           y_direction <= 1'b0; 
         end 
 	     else begin
         if(y_direction) begin
			 square_y1 <= square_y1 + 5;
			 square_y2 <= square_y2 + 5;
		end
		else begin
		     square_y1 <= square_y1 - 5;
		     square_y2 <= square_y2 - 5;
		end	
       end
      end
      
      
    //player movement  
     if(p1_up && valid_move_p1) begin
        player1_upper_limit <= player1_upper_limit - 5;
        player1_down_limit <= player1_down_limit - 5;
       end
      else if(p1_down && valid_move_p1) begin
        player1_down_limit <= player1_down_limit + 5;
        player1_upper_limit <= player1_upper_limit + 5;
      end
      else if(p2_up && valid_move_p2) begin
         player2_upper_limit <= player2_upper_limit - 5;
         player2_down_limit <= player2_down_limit - 5;
      end
      else if(p2_down && valid_move_p2) begin
         player2_down_limit <= player2_down_limit + 5;
         player2_upper_limit <= player2_upper_limit + 5;
      end
     end
    end
   end
  end
endmodule








