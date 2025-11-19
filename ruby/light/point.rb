# frozen_string_literal: true

module Light
  class Point
    attr_reader :intensity, :position

    def initialize(intensity, position)
      @intensity = intensity
      @position = position
    end

    def direction
      nil
    end
  end
end
