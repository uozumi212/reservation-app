class ReservationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_room, only: [ :new, :confirm, :create, :edit, :update ]
  before_action :set_reservation, only: [ :edit, :update ]

  def index
    @reservations = current_user.reservations
                                .includes(:room)
                                .order(created_at: :desc)
  end

  def new
    @reservation = current_user.reservations.build(room: @room)
  end

  def edit
  end

  def update
    if @reservation.update(reservation_params)
      redirect_to reservations_path, notice: "予約を更新しました"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def confirm
    # if request.get?
    #   redirect_to room_path(@room)
    #   return
    # end

    @reservation = current_user.reservations.build(reservation_params)
    @reservation.room = @room

    if @reservation.valid?
      set_confirmation_price
      render :confirm
    else
      flash.now[:alert] = "予約内容を確認してください"
      render "rooms/show", status: :unprocessable_entity
    end
  end

  def create
    @reservation = current_user.reservations.build(reservation_params)
    @reservation.room = @room

    if @reservation.save
      redirect_to reservations_path, notice: "予約を受け付けました"
    else
      flash.now[:alert] = "予約内容を確認してください"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reservation = current_user.reservations.find(params[:id])
    reservation.destroy

    redirect_to reservations_path,
                notice: "予約をキャンセルしました",
                status: :see_other
  end

  private

  def set_room
    @room = Room.find(params[:room_id])
  end

  def set_reservation
    @reservation = current_user.reservations.find_by!(
      id: params[:id],
      room: @room
    )
  end

  def reservation_params
    params.require(:reservation).permit(
      :checkin_at,
      :checkout_at,
      :guest_count
    )
  end

  def set_confirmation_price
    @nights = (@reservation.checkout_at - @reservation.checkin_at).to_i

    @payment_amount = @room.price.to_i * @nights * @reservation.guest_count.to_i
  end
end
