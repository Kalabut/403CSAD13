library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Модуль приймача UART (формат кадру 8N1)
entity uart_rx is
    generic (
        CLK_FREQ  : integer := 50_000_000; -- Тактова частота системи (Гц)
        BAUD_RATE : integer := 115200      -- Швидкість прийому (бод)
    );
    port (
        clk       : in  std_logic;                     -- Тактовий сигнал
        rst       : in  std_logic;                     -- Синхронне скидання (активний '1')
        rx_serial : in  std_logic;                     -- Послідовний вхід RXD
        rx_data   : out std_logic_vector(7 downto 0);  -- Прийнятий байт даних
        rx_valid  : out std_logic                      -- Імпульс готовності прийнятого байта
    );
end entity uart_rx;

architecture rtl of uart_rx is
    constant CLKS_PER_BIT : integer := CLK_FREQ / BAUD_RATE;

    -- Стани FSM приймача
    type state_t is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
    signal state    : state_t := IDLE;

    -- Двокаскадний синхронізатор вхідної лінії для усунення метастабільності
    signal rx_sync1 : std_logic := '1';
    signal rx_sync2 : std_logic := '1';

    -- Внутрішні лічильники та буферний регістр
    signal clk_cnt  : integer range 0 to CLKS_PER_BIT - 1 := 0;
    signal bit_idx  : integer range 0 to 7 := 0;
    signal data_reg : std_logic_vector(7 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                rx_sync1 <= '1';
                rx_sync2 <= '1';
                state    <= IDLE;
                clk_cnt  <= 0;
                bit_idx  <= 0;
                data_reg <= (others => '0');
                rx_data  <= (others => '0');
                rx_valid <= '0';
            else
                -- Синхронізація асинхронного сигналу RXD
                rx_sync1 <= rx_serial;
                rx_sync2 <= rx_sync1;
                rx_valid <= '0';

                case state is
                    -- Очікування спадного фронту стартового біта ('0')
                    when IDLE =>
                        clk_cnt <= 0;
                        bit_idx <= 0;
                        if rx_sync2 = '0' then
                            state <= START_BIT;
                        end if;

                    -- Перевірка стартового біта точно в його середині
                    when START_BIT =>
                        if clk_cnt = (CLKS_PER_BIT - 1) / 2 then
                            if rx_sync2 = '0' then
                                clk_cnt <= 0;
                                state   <= DATA_BITS;
                            else
                                -- Хибний старт (завада на лінії)
                                state   <= IDLE;
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    -- Зчитування 8 біт даних у середині кожного бітового інтервалу
                    when DATA_BITS =>
                        if clk_cnt = CLKS_PER_BIT - 1 then
                            clk_cnt           <= 0;
                            data_reg(bit_idx) <= rx_sync2;
                            if bit_idx = 7 then
                                bit_idx <= 0;
                                state   <= STOP_BIT;
                            else
                                bit_idx <= bit_idx + 1;
                            end if;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;

                    -- Перевірка стопового біта ('1') і фіксація байта
                    when STOP_BIT =>
                        if clk_cnt = CLKS_PER_BIT - 1 then
                            clk_cnt <= 0;
                            if rx_sync2 = '1' then
                                rx_data  <= data_reg;
                                rx_valid <= '1';
                            end if;
                            state <= IDLE;
                        else
                            clk_cnt <= clk_cnt + 1;
                        end if;
                end case;
            end if;
        end if;
    end process;
end architecture rtl;
