library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity lab5 is
	port (
		ADC_CLK_10 : in std_logic;
		KEY : in std_logic_vector(1 downto 0);
		SW : in std_logic_vector(9 downto 0);
		LEDR : out std_logic_vector(9 downto 0);
		HEX0 : out std_logic_vector(7 downto 0);
		HEX1 : out std_logic_vector(7 downto 0);
		HEX2 : out std_logic_vector(7 downto 0);
		HEX3 : out std_logic_vector(7 downto 0);
		HEX4 : out std_logic_vector(7 downto 0);
		HEX5 : out std_logic_vector(7 downto 0)
	);
end entity lab5;

architecture behavioral of lab5 is
	type state_type is (RESET, WAITING, BTNHOLD, BTNOFF, OFFHOLD, ADD);
	signal current_state, next_state: state_type;
	
	signal num1 : unsigned (3 downto 0) := X"0";
	signal num2 : unsigned (3 downto 0) := X"0";
	signal notAdded : std_logic := '1';
	signal addNum : unsigned (23 downto 0) := (others => '0');
	signal totalNum : unsigned (23 downto 0) := (others => '0');--X"BEEEEF";--
	
	signal holdCount : unsigned (3 downto 0) := (others => '0');
	signal offCount : unsigned (15 downto 0) := (others => '0');
	signal bigNum : unsigned (15 downto 0) := X"FF00";
	
	type MY_MEM is array (0 to 15) of std_logic_vector(7 downto 0);
	constant table1 : MY_MEM := (X"c0", X"f9", X"a4", X"b0", X"99", 
										 X"92", X"82", X"f8", X"80", X"90",
										 X"88", X"83", X"c6", X"a1", X"86", X"8e");
										 
	begin
		process (ADC_CLK_10)
		begin
			if rising_edge(ADC_CLK_10) then
				if KEY(1)= '0' then
					current_state <= RESET;--next_state;
				else
					current_state <= next_state;
				end if;
			end if;
		end process;
		
		process (current_state, KEY)--ADC_CLK_10--
		begin
			if rising_edge(ADC_CLK_10) then
			case current_state is
				when RESET =>
					--Reset the number
					totalNum <= (others => '0');--X"BEEEEF";--
					next_state <= WAITING;
				when WAITING =>
					holdCount <= (others => '0');
					offCount <= (others => '0');
					notAdded <= '1';
					bigNum <= X"FF00";
					if KEY(0) = '0' then
						next_state <= BTNHOLD;
					else
						next_state <= WAITING;
					end if;
				when BTNHOLD =>
					if KEY(0) = '0' then
						--If still held
						next_state <= ADD;
					else
						next_state <= BTNHOLD;
					end if;
					
				when BTNOFF =>
					if KEY(0) = '1' then
						next_state <= OFFHOLD;
						offCount <= (others => '0');
					else
						next_state <= BTNOFF;
					end if;
				
				when OFFHOLD =>
					if KEY(0) = '1' then
						if offCount >= bigNum then
							next_state <= WAITING;
						else
							offCount <= offCount + 1;
							next_state <= OFFHOLD;
						end if;
					else
						offCount <= (others => '0');
						next_state <= BTNHOLD;
					end if;
					
				when ADD =>
					--The button has been held and let go
					--Add the addNum to totalNum
					next_state <= BTNOFF;
					if notAdded = '1' then
						totalNum <= totalNum + addNum;
						notAdded <= '0';
					end if;
				
				when others =>
					next_state <= WAITING;
			end case;
			end if;
		end process;
	addNum(23 downto 10) <= (others => '0');
	addNum(9 downto 0) <= unsigned(SW);
	LEDR <= SW;
	HEX0 <= table1(to_integer(unsigned(totalNum(3 downto 0))));
	HEX1 <= table1(to_integer(unsigned(totalNum(7 downto 4))));
	HEX2 <= table1(to_integer(unsigned(totalNum(11 downto 8))));
	HEX3 <= table1(to_integer(unsigned(totalNum(15 downto 12))));
	HEX4 <= table1(to_integer(unsigned(totalNum(19 downto 16))));
	HEX5 <= table1(to_integer(unsigned(totalNum(23 downto 20))));
end architecture behavioral;