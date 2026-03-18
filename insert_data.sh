#! /bin/bash

if [[ $1 == "test" ]]
then
PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# clear tables

$PSQL "TRUNCATE TABLE games, teams"

# read CSV

tail -n +2 games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT W_GOALS O_GOALS
do

# winner

WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'" | xargs)

if [[ -z $WINNER_ID ]]
then
$PSQL "INSERT INTO teams(name) VALUES('$WINNER')"
WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'" | xargs)
fi

# opponent

OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'" | xargs)

if [[ -z $OPPONENT_ID ]]
then
$PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')"
OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'" | xargs)
fi

# insert game

$PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $W_GOALS, $O_GOALS)"
done
