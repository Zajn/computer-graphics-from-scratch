# frozen_string_literal: true

module Light
  class Directional
    attr_reader :intensity, :direction

    def initialize(intensity, direction)
      @intensity = intensity
      @direction = direction
    end

    def position
      nil
    end
  end
end
