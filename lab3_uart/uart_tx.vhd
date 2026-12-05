library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Модуль передавача UART (формат кадру 8N1)
entity uart_tx is
    generic (
        CLK_FREQ  : integer := 50_000_000; -- Тактова частота системи (Гц)
        BAUD_RATE : integer := 115200      -- Швидкість передачі (бод)
    );
    port (
        clk       : in  std_logic;                     -- Тактовий сигнал
        rst       : in  std_logic;                     -- Синхронне скидання (активний '1')
        tx_start  : in  std_logic;                     -- Імпульс запуску передачі
        tx_data   : in  std_logic_vector(7 downto 0);  -- Байт даних для передачі
        tx_serial : out std_logic;                     -- Послідовний вихід TXD
        tx_busy   : out std_logic;                     -- Прапорець зайнятості передавача
        tx_done   : out std_logic                      -- Імпульс завершення передачі
    );
end entity uart_tx;

architecture rtl of uart_tx is
    -- Кількість тактів на один біт даних (дільник частоти)
    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE;

    -- Стани скінченного автомата (FSM) передавача
    type state_t is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
    signal state    : state_t := IDLE;

    -- Внутрішні лічильники та регістр даних
    signal clk_cnt  : integer range 0 to CLKS_PER_BIT - 1 := 0;
    signal bit_idx  : integer range 0 to 7 := 0;
    signal data_reg : std_logic_vector(7 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state     <= IDLE;
                tx_serial <= '1'; -- Лінія UART у стані спокою має рівень '1'
                tx_busy   <= '0';
                tx_done   <= '0';
                clk_cnt   <= 0;
                bit_idx   <= 0;
                data_reg  <= (others => '0');
            else
                tx_done <= '0';

                case state is
                    -- Очікування команди запуску передачі
                    when IDLE =>
                        tx_serial <= '1';
                        tx_busy   <= '0';
                        clk_cnt   <= 0;
                        bit_idx   <= 0;
                        if tx_start = '1' then
                            data_reg <= tx_data;
                            tx_busy  <= '1';
                            state    <= START_BIT;
                        end if;

                    -- Формування стартового біта ('0')
                    when START_BIT =>
                        tx_serial <= '0';
                        if clk_cnt = CLKS_PER_BIT - 1 then
                            clk_cnt <= 0;
                            state   <= DATA_BITS;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    -- Послідовна передача 8 біт даних (від молодшого до старшого)
                    when DATA_BITS =>
                        tx_serial <= data_reg(bit_idx);
                        if clk_cnt = CLKS_PER_BIT - 1 then
                            clk_cnt <= 0;
                            if bit_idx = 7 then
                                bit_idx <= 0;
                                state   <= STOP_BIT;
                            else
                                bit_idx <= bit_idx + 1;
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    -- Формування стопового біта ('1')
                    when STOP_BIT =>
                        tx_serial <= '1';
                        if clk_cnt = CLKS_PER_BIT - 1 then
                            clk_cnt <= 0;
                            tx_done <= '1';
                            tx_busy <= '0';
                            state   <= IDLE;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture rtl;
