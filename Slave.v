module axi4_lite_slave #
(
    parameter ADDR_WIDTH = 4,
    parameter DATA_WIDTH = 32
)
(
    input  wire                     ACLK,
    input  wire                     ARESETn,

    // Write Address
    input  wire [ADDR_WIDTH-1:0]    AWADDR,
    input  wire                     AWVALID,
    output reg                      AWREADY,

    // Write Data
    input  wire [DATA_WIDTH-1:0]    WDATA,
    input  wire [(DATA_WIDTH/8)-1:0] WSTRB,
    input  wire                     WVALID,
    output reg                      WREADY,

    // Write Response
    output reg [1:0]                BRESP,
    output reg                      BVALID,
    input  wire                     BREADY,

    // Read Address
    input  wire [ADDR_WIDTH-1:0]    ARADDR,
    input  wire                     ARVALID,
    output reg                      ARREADY,

    // Read Data
    output reg [DATA_WIDTH-1:0]     RDATA,
    output reg [1:0]                RRESP,
    output reg                      RVALID,
    input  wire                     RREADY
);

    // ----------------------------
    // INTERNAL REGISTERS
    // ----------------------------
    reg [DATA_WIDTH-1:0] reg0, reg1, reg2, reg3;

    reg [ADDR_WIDTH-1:0] awaddr_reg;
    reg [DATA_WIDTH-1:0] wdata_reg;

    reg aw_done, w_done;

    // ----------------------------
    // WRITE ADDRESS CHANNEL
    // ----------------------------
    always @(posedge ACLK) begin
        if (!ARESETn)
            AWREADY <= 0;
        else if (!AWREADY && !aw_done)
            AWREADY <= 1;
        else if (AWVALID && AWREADY) begin
            AWREADY <= 0;
            awaddr_reg <= AWADDR;
            aw_done <= 1;
        end
    end

    // ----------------------------
    // WRITE DATA CHANNEL
    // ----------------------------
    always @(posedge ACLK) begin
        if (!ARESETn)
            WREADY <= 0;
        else if (!WREADY && !w_done)
            WREADY <= 1;
        else if (WVALID && WREADY) begin
            WREADY <= 0;
            wdata_reg <= WDATA;
            w_done <= 1;
        end
    end

    // ----------------------------
    // WRITE OPERATION
    // ----------------------------
    wire write_en = aw_done && w_done;

    always @(posedge ACLK) begin
        if (!ARESETn) begin
            reg0 <= 0; reg1 <= 0; reg2 <= 0; reg3 <= 0;
            aw_done <= 0; w_done <= 0;
        end else if (write_en) begin
            case (awaddr_reg[3:2])
                2'b00: reg0 <= wdata_reg;
                2'b01: reg1 <= wdata_reg;
                2'b10: reg2 <= wdata_reg;
                2'b11: reg3 <= wdata_reg;
            endcase

            aw_done <= 0;
            w_done  <= 0;
        end
    end

    // ----------------------------
    // WRITE RESPONSE
    // ----------------------------
    always @(posedge ACLK) begin
        if (!ARESETn) begin
            BVALID <= 0;
            BRESP  <= 2'b00;
        end else if (write_en)
            BVALID <= 1;
        else if (BVALID && BREADY)
            BVALID <= 0;
    end

    // ----------------------------
    // READ ADDRESS
    // ----------------------------
    reg [ADDR_WIDTH-1:0] araddr_reg;

    always @(posedge ACLK) begin
        if (!ARESETn)
            ARREADY <= 0;
        else if (!ARREADY)
            ARREADY <= 1;
        else if (ARVALID && ARREADY) begin
            ARREADY <= 0;
            araddr_reg <= ARADDR;
        end
    end

    // ----------------------------
    // READ DATA
    // ----------------------------
    always @(posedge ACLK) begin
        if (!ARESETn) begin
            RVALID <= 0;
            RDATA  <= 0;
            RRESP  <= 0;
        end else if (ARVALID && ARREADY) begin
            RVALID <= 1;
            case (ARADDR[3:2])
                2'b00: RDATA <= reg0;
                2'b01: RDATA <= reg1;
                2'b10: RDATA <= reg2;
                2'b11: RDATA <= reg3;
            endcase
        end else if (RVALID && RREADY)
            RVALID <= 0;
    end

endmodule
