# Nothing on the site needs a script, so none can run, whatever an archived post contains.
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :none
    policy.base_uri    :none
    policy.form_action :none
    policy.frame_ancestors :none
    policy.img_src     :self
    policy.style_src   :self
  end
end
