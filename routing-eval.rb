require 'json'
require 'open3'

$stdout.sync = true

dataset = JSON.parse(File.read(ARGV.fetch(0)))

dataset.each do |example|
  started = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  stdout, stderr, status = Open3.capture3(
    'ruby', 'script/agent_workflow.rb', example.fetch('task')
  )

  elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

  result = JSON.parse(stdout) if status.success?
  passed = !result.nil? && example.fetch('expected_routes').include?(result.fetch('route'))

  puts JSON.generate(
    id: example['id'],
    passed: passed,
    expected: example['expected_routes'],
    actual: result&.fetch('route'),
    assessment: result&.fetch('assessment'),
    error: status.success? ? nil : stderr,
    duration_seconds: elapsed.round(2),
    exit_code: status.exitstatus
  )
end

