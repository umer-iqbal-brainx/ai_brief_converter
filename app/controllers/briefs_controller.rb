class BriefsController < ApplicationController
  before_action :set_brief, only: %i[ show edit update destroy ]

  # GET /briefs or /briefs.json
  def index
    @briefs = Brief.all
  end

  # GET /briefs/1 or /briefs/1.json
  def show
  end

  # GET /briefs/new
  def new
    @brief = Brief.new
  end

  # GET /briefs/1/edit
  def edit
  end

  # POST /briefs or /briefs.json
  def create
    @brief = Brief.new(brief_params)
    @brief.status = 'draft' # Set initial status

    respond_to do |format|
      if @brief.save
        # Enqueue the AI brief analyzer job
        AiBriefAnalyzerJob.perform_later(@brief)

        format.html { redirect_to @brief, notice: "Brief was successfully created and is being analyzed." }
        format.json { render :show, status: :created, location: @brief }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @brief.errors, status: :unprocessable_entity }
      end
    end
  end

  def analyze
    @brief.status = 'analyzing'
    @brief.save
    AiBriefAnalyzerJob.perform_later(@brief)
    redirect_to @brief, notice: "Brief re-analysis initiated."
  end

  def clarify
    clarification_answers_params = params.require(:brief).permit(clarifications: [:id, :answer])
    # Iterate over submitted clarifications
    clarification_answers_params[:clarifications].each do |clarification_data|
      clarification = @brief.clarifications.find(clarification_data[:id])
      if clarification.update(answer: clarification_data[:answer], status: 'answered')
        # Optional: Add logic here if you want to perform actions per answered question
      end
    end

    # After clarifications are submitted, re-analyze the brief to generate new questions or finalize
    AiBriefAnalyzerJob.perform_later(@brief)

    redirect_to @brief, notice: "Clarifications submitted and brief re-analysis initiated."
  end

  def finalize
    if @brief.needs_clarification?
      redirect_to @brief, alert: "Cannot finalize brief. There are still pending clarification questions."
      return
    end

    # Generate structured specification
    spec_result = Ai::SpecGenerator.new(@brief).call
    if spec_result[:error]
      redirect_to @brief, alert: "Failed to generate specification: #{spec_result[:error]}"
      return
    end

    # Generate developer tasks
    task_result = Ai::TaskGenerator.new(@brief, @brief.generated_spec).call
    if task_result[:error]
      redirect_to @brief, alert: "Failed to generate tasks: #{task_result[:error]}"
      return
    end

    redirect_to @brief, notice: "Brief finalized, specification and tasks generated."
  end

  # PATCH/PUT /briefs/1 or /briefs/1.json
  def update
    respond_to do |format|
      if @brief.update(brief_params)
        format.html { redirect_to @brief, notice: "Brief was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @brief }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @brief.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /briefs/1 or /briefs/1.json
  def destroy
    @brief.destroy!

    respond_to do |format|
      format.html { redirect_to briefs_path, notice: "Brief was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_brief
      @brief = Brief.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def brief_params
      params.require(:brief).permit(:raw_text, :status)
    end
end