class ExpensesController < ApplicationController
	before_action :require_authentication
	before_action :set_expense, only: [:show, :update, :destroy]

	def index
		@expenses = current_user.expenses.recent
		@expenses = @expenses.by_category(params[:category]) if params[:category].present?

		if params[:start_date].present? && params[:end_date].present?
			@expenses = @expenses.by_date_range(params[:start_date], params[:end_date])
		end

		render json: {
			expenses: @expenses,
			total: @expenses.total_amount,
			count: @expenses.count
		}
	end

	def show
		render json: @expense
	end

	def create
		@expense = current_user.expenses.new(expense_params)

		if @expense.save
			render json: @expense, status: :created
		else
			render json: { errors: @expense.errors.full_messages }, status: :unprocessable_entity
		end
	end

	def update
		if @expense.update(expense_params)
			render json: @expense
		else
			render json: { errors:@expense.errors.full_messages }, status: :unprocessable_entity
		end
	end

	def destroy
		@expense.destroy
		head :no_content
	end

	def summary
		expenses = current_user.expenses

		summary = Expense::CATEGORIES.map do |category|
			category_expenses = expenses.where(category: category)
			{
				category: category,
				total: category_expenses.total_amount,
				count: category_expenses.count
			}
		end

		render json: {
			summary: summary,
			total: expenses.total_amount,
			count: expenses.count
		}
	end

	private

	def set_expense
		@expense = current_user.expenses.find(params[:id])
	rescue ActiveRecord::RecordNotFound
		render json: { error: "Expense not found" }, status: :not_found
	end

	def expense_params
		params.require(:expense).permit(:amount, :description, :category, :date)
	end
end
