class String
  # Adding color methods to String for the terminal
  def red; "\e[31m#{self}\e[0m" end
  def green; "\e[32m#{self}\e[0m" end
  def blue; "\e[34m#{self}\e[0m" end
  def yellow; "\e[33m#{self}\e[0m" end
  def magenta; "\e[35m#{self}\e[0m" end
  def cyan; "\e[36m#{self}\e[0m" end
  def white; "\e[37m#{self}\e[0m" end
end

class Mastermind
  COLORS = ["R", "G", "B", "Y", "M", "C"]

  def initialize
    @turn = 1
    @secret_code = []
    @game_over = false
  end

  def play
    puts "Welcome to Mastermind!"
    puts "Colors: [R]ed, [G]reen, [B]lue, [Y]ellow, [M]agenta, [C]yan"
    puts "Do you want to be the (1) BREAKER or (2) MAKER?"
    choice = gets.chomp.to_i

    if choice == 1
      play_breaker
    else
      play_maker
    end
  end

  private

  # --- MODE 1: HUMAN GUESSES ---
  def play_breaker
    @secret_code = COLORS.sample(4) # Computer generates random code
    puts "The computer has selected a secret code."
    
    until @game_over || @turn > 12
      puts "\n--- Turn #{@turn} / 12 ---"
      guess = get_human_guess
      check_guess(guess)
      @turn += 1
    end
    puts "Game Over! The code was #{@secret_code.join}" unless @game_over
  end

  # --- MODE 2: COMPUTER GUESSES ---
  def play_maker
    puts "Enter your secret code (e.g. RGBY):"
    @secret_code = get_human_guess
    
    # Store what the computer "knows" (nil means unknown slot)
    computer_knowledge = [nil, nil, nil, nil]

    until @game_over || @turn > 12
      puts "\n--- Turn #{@turn} / 12 ---"
      # Computer Logic: Keep known matches, randomize the rest
      guess = generate_smart_guess(computer_knowledge)
      
      puts "Computer guesses: #{guess.join}"
      sleep 1 # Add suspense
      
      # We check the guess against the user's secret code
      feedback = get_feedback(guess)
      display_feedback(feedback)

      if feedback[:exact] == 4
        puts "The Computer cracked your code!"
        @game_over = true
      else
        # Update Computer Knowledge: If a slot matched exactly, lock it in!
        # Note: In real Mastermind, you don't know WHICH slot matched.
        # But per the simplified rules, we allow the computer to 'lock' correct slots.
        guess.each_with_index do |color, index|
          if color == @secret_code[index]
            computer_knowledge[index] = color
          end
        end
      end
      @turn += 1
    end
    puts "The Computer failed! You win!" unless @game_over
  end

  # --- HELPERS ---

  def get_human_guess
    loop do
      print "Enter 4 colors (RGBYMC): "
      input = gets.chomp.upcase.chars
      if input.length == 4 && input.all? { |c| COLORS.include?(c) }
        return input
      else
        puts "Invalid input! Use 4 characters from: #{COLORS.join(', ')}"
      end
    end
  end

  def generate_smart_guess(knowledge)
    knowledge.map do |k|
      # If we know the color for this slot, use it. Otherwise, random.
      k.nil? ? COLORS.sample : k
    end
  end

  def check_guess(guess)
    feedback = get_feedback(guess)
    display_feedback(feedback)

    if feedback[:exact] == 4
      puts "CONGRATULATIONS! You broke the code!"
      @game_over = true
    end
  end

  # The Logic Brain: Calculating Red vs White pegs
  def get_feedback(guess)
    temp_secret = @secret_code.dup
    temp_guess = guess.dup
    exact_matches = 0
    near_matches = 0

    # Step 1: Find Exact Matches (Red Pegs)
    temp_guess.each_with_index do |char, i|
      if char == temp_secret[i]
        exact_matches += 1
        temp_secret[i] = nil # Remove from consideration
        temp_guess[i] = nil  # Remove from consideration
      end
    end

    # Step 2: Find Near Matches (White Pegs)
    # We only check remaining non-nil slots
    temp_guess.compact.each do |char|
      if temp_secret.include?(char)
        near_matches += 1
        # Remove ONE instance of that color from secret so we don't double count
        index = temp_secret.index(char) 
        temp_secret[index] = nil
      end
    end

    { exact: exact_matches, near: near_matches }
  end

  def display_feedback(feedback)
    print "Feedback: "
    feedback[:exact].times { print "● ".red }   # Red for exact
    feedback[:near].times { print "○ ".white }  # White for near
    puts ""
  end
end

# Start Game
game = Mastermind.new
game.play
