module Admin
  class HeroSlidesController < Admin::BaseController
    before_action :set_hero_slide, only: [:edit, :update, :destroy]

    def index
      @hero_slides = HeroSlide.all
    end

    def new
      @hero_slide = HeroSlide.new(position: (HeroSlide.maximum(:position) || 0) + 1)
    end

    def create
      @hero_slide = HeroSlide.new(hero_slide_params)
      if @hero_slide.save
        redirect_to admin_hero_slides_path, notice: "Hero slide created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @hero_slide.update(hero_slide_params)
        redirect_to admin_hero_slides_path, notice: "Hero slide updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @hero_slide.destroy
      redirect_to admin_hero_slides_path, notice: "Hero slide deleted."
    end

    private

    def set_hero_slide
      @hero_slide = HeroSlide.find(params[:id])
    end

    def hero_slide_params
      params.require(:hero_slide).permit(:eyebrow, :headline, :subhead, :cta_text, :cta_url, :position, :active, :image)
    end
  end
end
