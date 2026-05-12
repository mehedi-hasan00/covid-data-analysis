-- select data that we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
from CovidDeaths
where continent is not null
order by 1,2 ;

-- looking at total_cases vs total_deaths
-- shows likelihood of dying if you contract covid in your country
select location, date, total_cases, total_deaths, round((total_deaths/total_cases)*100,2) as death_percentage
from CovidDeaths
where continent is not null and
location = 'Bangladesh'
order by 1,2 

-- Looking at Total Cases vs Population
-- shows what percentage of population got covid
select location, date, population, total_cases,  round((total_cases/population)*100,2) as cases_percentage
from CovidDeaths
where continent is not null and
location = 'Bangladesh'
order by 1,2 

-- Looking at countries highest Infection rate compared to population
select location, population, max(total_cases) as highest_infection_count,  max(round((total_cases/population)*100,2)) as percentage_infection
from CovidDeaths
where continent is not null
group by location, population
order by percentage_infection desc

-- Showing countries with highest Death count per population
select location, population, max(total_deaths) as highest_death_count,
  max(round((total_deaths/population)*100,2)) as percentage_death_per_population
from CovidDeaths
where continent is not null
group by location, population
order by highest_death_count desc

-- let's break things down  by continent
select location, max(total_deaths) as highest_death_count,
  max(round((total_deaths/population)*100,2)) as percentage_death_per_population
from CovidDeaths
where continent is null
group by location
order by highest_death_count desc

-- showing continent with highest Death Count
select continent, max(total_deaths) as highest_death_count
from CovidDeaths
where continent is not null
group by continent
order by highest_death_count desc

-- global number
select `date`, sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, sum(new_deaths)/sum(new_cases) *100 as death_percentage
from CovidDeaths
where continent is not null
group by `date`
order by 1,2


-- overall number

select  sum(new_cases) as total_cases, sum(new_deaths) as total_deaths, sum(new_deaths)/sum(new_cases) *100 as death_percentage
from CovidDeaths
where continent is not null
-- group by `date`
-- order by 1,2


-- join two table

select * 
from CovidDeaths dea
join CovidVaccination vac 
on dea.location = vac.location
and dea.`date` = vac.`date`

-- looking at total population vs vaccination
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from CovidDeaths dea
join CovidVaccination vac 
on dea.location = vac.location
and dea.`date` = vac.`date`
where dea.continent is not null
order by 2,3

with PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from CovidDeaths dea
join CovidVaccination vac 
on dea.location = vac.location
and dea.`date` = vac.`date`
where dea.continent is not null
order by 2,3
)
select *, (RollingPeopleVaccinated/ population)*100
from PopvsVac

-- create new table
drop table if exists PercentPopulationVaccinated;
create table PercentPopulationVaccinated
(continent varchar(255),
location varchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated DOUBLE
);
 insert into PercentPopulationVaccinated
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from CovidDeaths dea
join CovidVaccination vac 
on dea.location = vac.location
and dea.`date` = vac.`date`
-- where dea.continent is not null


-- create view table
select * from PercentPopulationVaccinated
percentpopulationvaccinated_view
create view  PercentPopulationVaccinated_view as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(vac.new_vaccinations) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from CovidDeaths dea
join CovidVaccination vac 
on dea.location = vac.location
and dea.`date` = vac.`date`
where dea.continent is not null







