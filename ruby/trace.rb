# frozen_string_literal: true

require 'debug'
require 'sdl2'
require 'matrix'
require_relative 'color'
require_relative 'light/ambient'
require_relative 'light/point'
require_relative 'light/directional'

CANVAS_WIDTH = 600
CANVAS_HEIGHT = 600
VIEWPORT_SIZE = 1 # 1 in "real world" units
PROJECTION_PLANE_Z = 1

class Sphere
  attr_reader :center, :radius, :color

  def initialize(center:, radius:, color:)
    @center = center
    @radius = radius
    @color = color
  end
end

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
    @spheres = [
      Sphere.new(center: Vector[0, -1, 3], radius: 1, color: Color::RED),
      Sphere.new(center: Vector[2, 0, 4], radius: 1, color: Color::BLUE),
      Sphere.new(center: Vector[-2, 0, 4], radius: 1, color: Color::GREEN),
    ]

    @lights = [
      Light::Ambient.new(0.2),
      Light::Point.new(0.6, Vector[2, 1, 0]),
      Light::Directional.new(0.2, Vector[1, 4, 4]),
    ]
  end

  def put_pixel(x, y, color)
    x = CANVAS_WIDTH / 2 + x
    y = CANVAS_HEIGHT / 2 - y - 1

    return if x.negative? || y.negative? || x >= CANVAS_WIDTH || y >= CANVAS_HEIGHT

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

  def canvas_to_viewport(x, y)
    Vector[
      (x * VIEWPORT_SIZE).fdiv(CANVAS_WIDTH),
      (y * VIEWPORT_SIZE).fdiv(CANVAS_HEIGHT),
      PROJECTION_PLANE_Z,
    ]
  end

  def render
    (-CANVAS_WIDTH / 2).upto(CANVAS_WIDTH / 2) do |x|
      (-CANVAS_HEIGHT / 2).upto(CANVAS_HEIGHT / 2) do |y|
        direction = canvas_to_viewport(x, y)
        color = trace_ray(@origin, direction, 1, Float::INFINITY)
        put_pixel(x, y, color)
      end
    end

    @renderer.present
  end

  def trace_ray(origin, direction, t_min, t_max)
    closest_t = Float::INFINITY
    closest_sphere = nil

    @spheres.each do |sphere|
      t1, t2 = intersect_ray_sphere(origin, direction, sphere)
      if t1.between?(t_min, t_max) && t1 < closest_t
        closest_t = t1
        closest_sphere = sphere
      end

      if t2.between?(t_min, t_max) && t2 < closest_t
        closest_t = t2
        closest_sphere = sphere
      end
    end

    return Color::WHITE if closest_sphere.nil?

    # Compute lighting
    point = origin + closest_t * direction
    normal = point - closest_sphere.center
    normal /= normal.magnitude

    lighting_intensity = compute_lighting(point, normal)
    color = closest_sphere.color.map { |channel| channel * lighting_intensity }
    # TODO: figure out a better way to do this
    color[-1] = 255
    color
  end

  def intersect_ray_sphere(origin, direction, sphere)
    radius = sphere.radius
    co = origin - sphere.center

    a = direction.dot(direction)
    b = 2 * co.dot(direction)
    c = co.dot(co) - radius * radius

    discriminant = b * b - 4 * a * c

    return [Float::INFINITY, Float::INFINITY] if discriminant.negative?

    t1 = (-b + Math.sqrt(discriminant)) / (2 * a)
    t2 = (-b - Math.sqrt(discriminant)) / (2 * a)

    [t1, t2]
  end

  def compute_lighting(point, normal)
    intensity = 0.0
    big_l = nil

    @lights.each do |light|
      if light.is_a?(Light::Ambient)
        intensity += light.intensity
      else
        big_l = if light.is_a?(Light::Point)
                  light.position - point
                else
                  light.direction
                end

        n_dot_l = normal.dot(big_l)
        if n_dot_l.positive?
          intensity += light.intensity * n_dot_l / normal.magnitude * big_l.magnitude
        end
      end
    end

    intensity
  end
end

starting = Process.clock_gettime(Process::CLOCK_MONOTONIC)
Scene.new.render
ending = Process.clock_gettime(Process::CLOCK_MONOTONIC)

puts(format('Rendering complete in %f seconds', ending - starting))

loop do
  while (ev = SDL2::Event.poll)
    exit if ev.is_a?(SDL2::Event::KeyDown) && ev.scancode == SDL2::Key::Scan::ESCAPE
    exit if ev.is_a?(SDL2::Event::Window) && ev.event == SDL2::Event::Window::CLOSE
  end
end
