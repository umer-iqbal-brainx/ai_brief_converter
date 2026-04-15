module BriefsHelper
  def brief_status_color(status)
    case status
    when 'draft'
      "text-gray-500"
    when 'analyzing'
      "text-blue-500"
    when 'needs_clarification'
      "text-orange-500"
    when 'finalized'
      "text-green-600"
    when 'spec_generated'
      "text-green-700"
    when 'tasks_generated'
      "text-green-800"
    when 'error'
      "text-red-600"
    else
      "text-gray-500"
    end
  end
end