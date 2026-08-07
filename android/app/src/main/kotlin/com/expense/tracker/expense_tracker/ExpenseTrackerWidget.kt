package com.expense.tracker.expense_tracker

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.NumberFormat
import java.util.Locale

class ExpenseTrackerWidget : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onEnabled(context: Context) {
        // Enter relevant functionality for when the first widget is created
    }

    override fun onDisabled(context: Context) {
        // Enter relevant functionality for when the last widget is disabled
    }

    companion object {
        fun updateAppWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val widgetData = HomeWidgetPlugin.getData(context)
            val views = RemoteViews(context.packageName, R.layout.expense_tracker_widget)

            // Get data from shared preferences
            val remaining = widgetData.getFloat("remaining", 0f).toDouble()
            val spent = widgetData.getFloat("spent", 0f).toDouble()
            val budget = widgetData.getFloat("budget", 100f).toDouble()
            val status = widgetData.getString("status", "good") ?: "good"

            // Format currency
            val currencyFormat = NumberFormat.getCurrencyInstance(Locale("en", "IN"))
            currencyFormat.maximumFractionDigits = 0

            // Update views
            views.setTextViewText(R.id.remaining_amount, currencyFormat.format(Math.abs(remaining)))
            views.setTextViewText(R.id.spent_amount, "Spent: ${currencyFormat.format(spent)}")
            views.setTextViewText(R.id.budget_amount, "Budget: ${currencyFormat.format(budget)}")

            // Update status label
            val statusLabel = when {
                remaining < 0 -> "Over by"
                else -> "Remaining"
            }
            views.setTextViewText(R.id.status_label, statusLabel)

            // Set background color based on status
            val backgroundResource = when (status) {
                "good" -> R.drawable.widget_background_good
                "warning" -> R.drawable.widget_background_warning
                "danger" -> R.drawable.widget_background_danger
                else -> R.drawable.widget_background_good
            }
            views.setInt(R.id.widget_container, "setBackgroundResource", backgroundResource)

            // Set up click intent to open app
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_container, pendingIntent)

            // Set up add expense button
            val addExpenseIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
                data = Uri.parse("expensetracker://add_expense")
            }
            val addExpensePendingIntent = PendingIntent.getActivity(
                context,
                1,
                addExpenseIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.add_expense_button, addExpensePendingIntent)

            // Update the widget
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}