#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

SERVICES="$($PSQL "select service_id, name from services;")"

MAIN_MENU(){
	if [[ $1 ]]
	then
		echo $1
	fi
	echo -e "\nPlease enter the service number you would like to get ?"
	while IFS="|" read SERVICE_ID SERVICE_NAME
		do
			echo "$SERVICE_ID) $SERVICE_NAME"
		done <<< "$SERVICES"
	read SERVICE_ID_SELECTED
	SERVICE_NAME="$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")"
	if [[ -z $SERVICE_NAME ]]
	then
		MAIN_MENU "The service number is not attributed. Please select a valid service number."
	else
		echo -e "\nPlease enter your phone number: "
		read CUSTOMER_PHONE
		PHONE_NUMBER="$($PSQL "SELECT phone FROM customers where phone='$CUSTOMER_PHONE';")"

		if [[ -z $PHONE_NUMBER ]]
		then
			echo -e "\nPlease enter your name: "
			read CUSTOMER_NAME
			INSERT_CUSTOMER="$($PSQL "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")"
			CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")"
		else
			CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")"
			CUSTOMER_NAME="$($PSQL "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID;")"
		fi
		
		echo -e "\nPlease enter a time: "
		read SERVICE_TIME
		INSERT_APPOINTMENT="$($PSQL "INSERT INTO appointments(service_id, customer_id, time) VALUES ($SERVICE_ID_SELECTED, $CUSTOMER_ID, '$SERVICE_TIME');")"

		echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
	fi
}


MAIN_MENU
