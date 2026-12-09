-------------------------------------------------------------------------------
-- Title      : OpenBlaze8 RegFile
-- Project    : OpenBlaze8
-------------------------------------------------------------------------------
-- File       : OpenBlaze8_RegFile.vhd
-- Author     : mrosiere
-- Company    : 
-- Created    : 2014-05-21
-- Last update: 2025-11-05
-- Platform   : 
-- Standard   : VHDL'87
-------------------------------------------------------------------------------
-- Description: 
-------------------------------------------------------------------------------
-- Copyright (c) 2014 
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2014-05-21  1.0      mrosiere	Created
-- 2025-11-05  1.1      mrosiere Add parameter for sync/async regfile
-- 2026-12-08  1.2      mrosiere SIM_RANDOM_INIT => true (simulation only)
-------------------------------------------------------------------------------

library ieee;
use     ieee.std_logic_1164.all;
use     ieee.numeric_std.all;
library asylum;
use     asylum.math_pkg.all;
use     asylum.ram_pkg.all;

entity OpenBlaze8_RegFile is
  -- =====[ Parameters ]==========================
  generic (
     size_data      : natural := 8;
     nb_reg         : natural := 16;
     SYNC_READ      : boolean := false
   );
  -- =====[ Interfaces ]==========================
  port (
    clock_i              : in  std_logic;
    clock_enable_i       : in  std_logic;
    reset_i              : in  std_logic; -- synchronous reset

    regx_read_en_i       : in  std_logic;
    regx_write_en_i      : in  std_logic;
    regx_addr_i          : in  std_logic_vector(log2(nb_reg) downto 1);
    regx_data_i          : in  std_logic_vector(size_data downto 1);
    regx_data_o          : out std_logic_vector(size_data downto 1);

    regy_read_en_i       : in  std_logic;
    regy_addr_i          : in  std_logic_vector(log2(nb_reg) downto 1);
    regy_data_o          : out std_logic_vector(size_data downto 1)
    );
end OpenBlaze8_RegFile;

architecture rtl of OpenBlaze8_RegFile is

--signal resetn : std_logic;
  
begin  -- rtl

--resetn <= not reset_i;
  -----------------------------------------------------------------------------
  -- RegFile output
  -----------------------------------------------------------------------------
  -- SIM_RANDOM_INIT => true : simulation only, no effect on synthesis. The
  -- registers start with a pseudo-random content, like the unknown
  -- power-up content of the FPGA RAM, instead of 'U' : a register read
  -- before any write gives a defined value and the simulation goes on
  -- instead of propagating 'X'.
  RAMx : ram_1r1w
    generic map (
      WIDTH           => size_data
     ,DEPTH           => nb_reg
     ,SYNC_READ       => SYNC_READ
     ,SIM_RANDOM_INIT => true
      )
    port map(
      clk_i   => clock_i
     ,cke_i   => clock_enable_i
--   ,rstn_i  => resetn      
     ,re_i    => regx_read_en_i
     ,raddr_i => regx_addr_i
     ,rdata_o => regx_data_o
     ,we_i    => regx_write_en_i
     ,waddr_i => regx_addr_i
     ,wdata_i => regx_data_i
      );

  RAMy : ram_1r1w
    generic map (
      WIDTH           => size_data
     ,DEPTH           => nb_reg
     ,SYNC_READ       => SYNC_READ
     ,SIM_RANDOM_INIT => true
      )
    port map(
      clk_i   => clock_i
     ,cke_i   => clock_enable_i
--   ,rstn_i  => resetn      
     ,re_i    => regy_read_en_i
     ,raddr_i => regy_addr_i
     ,rdata_o => regy_data_o
     ,we_i    => regx_write_en_i
     ,waddr_i => regx_addr_i
     ,wdata_i => regx_data_i
      );

end rtl;
