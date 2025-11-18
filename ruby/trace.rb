# frozen_string_literal: true

require 'sdl2'
require 'matrix'

CANVAS_WIDTH = 600
CANVAS_HEIGHT = 600

def put_pixel(x, y, color)
  @renderer.draw_color = color
  @renderer.draw_point(x, y)
end

def canvas_to_viewport(x, y)
  x * viewport_width
end

origin = Vector[0, 0, 0]

# (-CANVAS_WIDTH / 2).upto(CANVAS_WIDTH / 2) do |x|
#   (-CANVAS_HEIGHT / 2).upto(CANVAS_HEIGHT / 2) do |y|
#     big_d = canvas_to_view_port(x, y)
#     color = trace_ray(origin, big_d, 1, Float::INFINITY)
#     put_pixel(x, y, color)
#   end
# end

class Scene
  def initialize
    @origin = Vector[0, 0, 0]

    @window ||= SDL2::Window.create(
      'Scene',
      SDL2::Window::POS_CENTERED,
      SDL2::Window::POS_CENTERED,
      CANVAS_WIDTH,
      CANVAS_HEIGHT,
      SDL2::Window::Flags::ALLOW_HIGHDPI
    )

    @renderer = @window.create_renderer(-1, SDL2::Renderer::Flags::ACCELERATED)
  end

  def put_pixel(x, y, color)
    @renderer.draw_color = color
    @renderer.draw_point(x, y)
  end

  def test_render
    (1..600).each do |x|
      (1..600).each do |y|
        put_pixel(x, y, [x % 255, y % 255, (x + y) % 255, 255])
      end
    end

    @renderer.present
  end
end

Scene.new.test_render
loop do
  while (ev = SDL2::Event.poll)
    exit if ev.is_a?(SDL2::Event::KeyDown) && ev.scancode == SDL2::Key::Scan::ESCAPE
    exit if ev.is_a?(SDL2::Event::Window) && ev.event == SDL2::Event::Window::CLOSE
  end
end
