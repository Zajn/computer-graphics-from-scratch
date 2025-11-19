# frozen_string_literal: true

module Light
  class Ambient
    attr_reader :intensity

    def initialize(intensity)
      @intensity = intensity
    end

    def direction
      nil
    end

    def position
      nil
    end
  end
end
