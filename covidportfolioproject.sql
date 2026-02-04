-- Exploration of Our World in Data, Coronavirus (Covid-19) Deaths Dataset
-- Skills used: Joins, CTE, Temp Tables, Windows Functions, Aggregate Functions, Views, Converting Data Types

-- Check data
select *
from CovidPortfolioProject..covid_deaths
order by 1,2

-- Remove unnecessary/redundant country variable
select *
from CovidPortfolioProject..covid_deaths
where not country = '"World excl. China'
and not country like '%income%'
and not country like '%olympics%'
order by 1,2

-- select data being used
select country, date, total_cases, new_cases, total_deaths, population
from CovidPortfolioProject..covid_deaths
where not country = '"World excl. China'
and not country like '%income%'
and not country like '%olympics%'
order by 1,2

-- Total cases vs. total deaths
-- Likelihood of death if contracted, in the US
Select country, cast(date as Date), total_cases, total_deaths, try_cast(total_deaths as float)/nullif(try_cast(total_cases as float),0)*100 as DeathPercentage
From CovidPortfolioProject..covid_deaths
where country = 'United States'
Order by 2

-- Total cases vs population
-- What percentage of US population has gotten covid
Select country, cast(date as Date), total_cases, population, try_cast(total_cases as float)/try_cast(population as float)*100 as PercentInfected
From CovidPortfolioProject..covid_deaths
where country = 'United States'
Order by 2

-- countries with highest infection rate compared to population
Select country,  max(total_cases) as HighestInfectionCount, population, max(try_cast(total_cases as float)/nullif(try_cast(population as float),0))*100 as PercentPopInfected
From CovidPortfolioProject..covid_deaths
where not country like '%excl%'
group by country, population
Order by PercentPopInfected desc

-- Countries with highest mortality per population
Select country,  max(cast(total_deaths as int)) as TotalDeathCount
From CovidPortfolioProject..covid_deaths
where not country like '%excl%' 
group by country
Order by TotalDeathCount desc

-- Continents with highest mortality
Select continent,  max(try_cast(total_deaths as int)) as TotalDeathCount
From CovidPortfolioProject..covid_deaths
where continent is not null
group by continent
Order by TotalDeathCount desc

-- Global Numbers
Select cast(date as Date), max(cast(total_cases as bigint)) as total_cases, max(cast(total_deaths as bigint)) as total_deaths, 
max(cast(total_deaths as bigint))/nullif(max(cast(total_cases as bigint)),0) *100  as DeathPercentage
From CovidPortfolioProject..covid_deaths
where not country like '%excl%' 
and continent is not null
group by date
Order by 1,2

-- Total population vs vaccination
select dea.continent, dea.country, cast(dea.date as Date), dea.population, vac.new_vaccinations, 
sum(try_cast(vac.new_vaccinations as bigint)) over (partition by dea.country order by dea.country, cast(dea.date as Date)) as RollingPeopleVaccinated,

from CovidPortfolioProject..covid_deaths dea
join CovidPortfolioProject..covid_vaccinations vac
	on dea.country = vac.country
	and dea.date = vac.date
where not dea.country like '%excl%' 
and dea.country <> 'Africa' and dea.country <> 'Asia' and dea.country <> 'North America' and dea.country <> 'South America' and dea.country <> 'Europe'
and dea.continent is not null
order by 2,3


--Use CTE

with PopvsVac (continent, country, date, population, new_vaccinations, RollingPeopleVaccinated) 
as 
(
select dea.continent, dea.country, cast(dea.date as Date), dea.population, vac.new_vaccinations, 
sum(try_cast(vac.new_vaccinations as bigint)) over (partition by dea.country order by dea.country, cast(dea.date as Date)) as RollingPeopleVaccinated
From CovidPortfolioProject..covid_deaths dea
join CovidPortfolioProject..covid_vaccinations vac
	on dea.country = vac.country
	and dea.date = vac.date
where not dea.country like '%excl%' 
and dea.country <> 'Africa' and dea.country <> 'Asia' and dea.country <> 'North America' and dea.country <> 'South America' and dea.country <> 'Europe'
and dea.continent is not null
--order by 2,3
)

Select *--, (cast(RollingPeopleVaccinated as float)/nullif(cast(population as bigint),0)) * 100
from PopvsVac

--With temp table

Drop table if exists #PercentPopulationVaccinated
create table #PercentPopulationVaccinated
(
continent varchar(50),
country varchar(50),
date varchar(50),
population varchar(50),
new_vaccinations varchar(50),
RollingPeopleVaccinated numeric
)

insert into #PercentPopulationVaccinated

select dea.continent, dea.country, cast(dea.date as Date), dea.population, vac.new_vaccinations, 
sum(try_cast(vac.new_vaccinations as bigint)) over (partition by dea.country order by dea.country, cast(dea.date as Date)) as RollingPeopleVaccinated
From CovidPortfolioProject..covid_deaths dea
join CovidPortfolioProject..covid_vaccinations vac
	on dea.country = vac.country
	and dea.date = vac.date
where not dea.country like '%excl%' 
and dea.country <> 'Africa' and dea.country <> 'Asia' and dea.country <> 'North America' and dea.country <> 'South America' and dea.country <> 'Europe'
and dea.continent is not null
--order by 2,3

Select *, (cast(RollingPeopleVaccinated as float)/nullif(cast(population as bigint),0)) * 100
from #PercentPopulationVaccinated

drop view [PercentPopulationVaccinated]
--Creating view to store data for later visualizations
--MAKE SURE SELECTED DATABASE IS CORRECT

Create view PercentPopulationVaccinated as
select dea.continent, dea.country, dea.date, dea.population, vac.new_vaccinations, 
sum(try_cast(vac.new_vaccinations as bigint)) over (partition by dea.country order by dea.country, cast(dea.date as Date)) as RollingPeopleVaccinated
From CovidPortfolioProject..covid_deaths dea
join CovidPortfolioProject..covid_vaccinations vac
	on dea.country = vac.country
	and dea.date = vac.date
where not dea.country like '%excl%' 
and dea.country <> 'Africa' and dea.country <> 'Asia' and dea.country <> 'North America' and dea.country <> 'South America' and dea.country <> 'Europe'
and dea.continent is not null

