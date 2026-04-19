`timescale 1ns/1ps

module tb_axi;

    reg ACLK;
    reg ARESETn;

    // Write Address
    reg [3:0] AWADDR;
    reg AWVALID;
    wire AWREADY;

    // Write Data
    reg [31:0] WDATA;
    reg [3:0]  WSTRB;
    reg WVALID;
    wire WREADY;

    // Write Response
    wire [1:0] BRESP;
    wire BVALID;
    reg BREADY;

    // Read Address
    reg [3:0] ARADDR;
    reg ARVALID;
    wire ARREADY;

    // Read Data
    wire [31:0] RDATA;
    wire [1:0] RRESP;
    wire RVALID;
    reg RREADY;

    // DUT
    axi4_lite_slave dut (
        .ACLK(ACLK),
        .ARESETn(ARESETn),
        .AWADDR(AWADDR),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),
        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WVALID(WVALID),
        .WREADY(WREADY),
        .BRESP(BRESP),
        .BVALID(BVALID),
        .BREADY(BREADY),
        .ARADDR(ARADDR),
        .ARVALID(ARVALID),
        .ARREADY(ARREADY),
        .RDATA(RDATA),
        .RRESP(RRESP),
        .RVALID(RVALID),
        .RREADY(RREADY)
    );

    // Clock
    initial ACLK = 0;
    always #5 ACLK = ~ACLK;

    // ----------------------------
    // WRITE TASK (Decoupled)
    // ----------------------------
    task axi_write(input [3:0] addr, input [31:0] data);
    begin
        // Address phase
        @(posedge ACLK);
        AWADDR  <= addr;
        AWVALID <= 1;

        wait (AWREADY);
        @(posedge ACLK);
        AWVALID <= 0;

        // Delay (forces independence)
        repeat(2) @(posedge ACLK);

        // Data phase
        WDATA  <= data;
        WSTRB  <= 4'hF;
        WVALID <= 1;

        wait (WREADY);
        @(posedge ACLK);
        WVALID <= 0;

        // Response phase
        BREADY <= 1;
        wait (BVALID);
        @(posedge ACLK);
        BREADY <= 0;
    end
    endtask

    // ----------------------------
    // READ TASK
    // ----------------------------
    task axi_read(input [3:0] addr);
    begin
        @(posedge ACLK);
        ARADDR  <= addr;
        ARVALID <= 1;

        wait (ARREADY);
        @(posedge ACLK);
        ARVALID <= 0;

        RREADY <= 1;
        wait (RVALID);

        $display("READ ADDR = %h DATA = %h", addr, RDATA);

        @(posedge ACLK);
        RREADY <= 0;
    end
    endtask

    // ----------------------------
    // TEST
    // ----------------------------
    initial begin
        // Initialize everything (VERY IMPORTANT → avoids Z)
        ACLK = 0;
        ARESETn = 0;

        AWADDR = 0; AWVALID = 0;
        WDATA = 0;  WVALID = 0; WSTRB = 0;
        BREADY = 0;

        ARADDR = 0; ARVALID = 0;
        RREADY = 0;

        // Reset
        #20;
        ARESETn = 1;

        // ----------------------------
        // WRITE TESTS
        // ----------------------------
        axi_write(4'h0, 32'hAABBCCDD);
        axi_write(4'h4, 32'h11223344);

        // ----------------------------
        // READ TESTS
        // ----------------------------
        axi_read(4'h0);
        axi_read(4'h4);

        #50;
        $finish;
    end

endmodule
