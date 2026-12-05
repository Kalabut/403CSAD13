library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Тестбенч для функціональної верифікації UART Tx та Rx (режим loopback)
entity uart_tb is
end entity uart_tb;

architecture sim of uart_tb is
    constant CLK_PERIOD : time    := 20 ns;      -- 50 МГц
    constant CLK_FREQ   : integer := 50_000_000;
    constant BAUD_RATE  : integer := 115200;

    signal clk         : std_logic := '0';
    signal rst         : std_logic := '1';
    signal tx_start    : std_logic := '0';
    signal tx_data     : std_logic_vector(7 downto 0) := (others => '0');
    signal serial_line : std_logic := '1';
    signal tx_busy     : std_logic;
    signal tx_done     : std_logic;
    signal rx_data     : std_logic_vector(7 downto 0);
    signal rx_valid    : std_logic;
    signal sim_done    : boolean := false;

    type byte_array_t is array (natural range <>) of std_logic_vector(7 downto 0);
    constant TEST_BYTES : byte_array_t := (x"55", x"A3", x"41");
begin
    -- Генератор тактового сигналу 50 МГц
    clk_proc : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Підключення досліджуваного модуля (TX з'єднаний напряму з RX)
    dut : entity work.uart_top
        generic map (
            CLK_FREQ  => CLK_FREQ,
            BAUD_RATE => BAUD_RATE
        )
        port map (
            clk       => clk,
            rst       => rst,
            tx_start  => tx_start,
            tx_data   => tx_data,
            tx_serial => serial_line,
            tx_busy   => tx_busy,
            tx_done   => tx_done,
            rx_serial => serial_line,
            rx_data   => rx_data,
            rx_valid  => rx_valid
        );

    -- Сценарій тестування
    stim_proc : process
    begin
        -- Початкове скидання
        rst <= '1';
        wait for 5 * CLK_PERIOD;
        rst <= '0';
        wait for 5 * CLK_PERIOD;

        -- Послідовна передача та перевірка 3 тестових байтів
        for i in TEST_BYTES'range loop
            tx_data  <= TEST_BYTES(i);
            tx_start <= '1';
            wait for CLK_PERIOD;
            tx_start <= '0';

            -- Очікування завершення прийому байта
            wait until rx_valid = '1';
            wait for CLK_PERIOD;

            assert rx_data = TEST_BYTES(i)
                report "MISMATCH! Expected " & integer'image(to_integer(unsigned(TEST_BYTES(i)))) &
                       ", got " & integer'image(to_integer(unsigned(rx_data)))
                severity failure;

            report "PASS: Byte #" & integer'image(i) & " transmitted and received correctly!";
            if tx_busy = '1' then
                wait until tx_busy = '0';
            end if;
            wait for 20 * CLK_PERIOD;
        end loop;

        report "ALL UART TESTS PASSED!";
        sim_done <= true;
        wait;
    end process;
end architecture sim;
