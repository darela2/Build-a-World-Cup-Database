#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -q -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -q -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

$($PSQL "TRUNCATE TABLE games, teams;")

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
 do
  if [[ $YEAR != "year" ]]
  then
    WINNER_ESCAPED=${WINNER//\'/\'\'}
    OPPONENT_ESCAPED=${OPPONENT//\'/\'\'}

    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER_ESCAPED'")
    if [[ -z $WINNER_ID ]]
    then
      $($PSQL "INSERT INTO teams(name) VALUES('$WINNER_ESCAPED')")
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER_ESCAPED'")
    fi

    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT_ESCAPED'")
    if [[ -z $OPPONENT_ID ]]
    then
      $($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT_ESCAPED')")
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT_ESCAPED'")
    fi

    $($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
  fi
 done < games.csv
