module ApplicationHelper
  # Icons from Heroicons, drawn in the text color by CSS (see .icon in application.css).
  def icon(name)
    tag.span class: "icon icon-#{name}", aria: { hidden: true }
  end
end
