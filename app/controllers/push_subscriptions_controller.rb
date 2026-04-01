class PushSubscriptionsController < ApplicationController
  # POST /push_subscription
  # Reçoit l'objet PushSubscription du navigateur et le stocke
  def create
    subscription = params.require(:subscription).permit(:endpoint, keys: [:p256dh, :auth])
    current_user.update(push_subscription: subscription.to_json)
    head :ok
  end

  # DELETE /push_subscription
  def destroy
    current_user.update(push_subscription: nil)
    head :ok
  end
end
